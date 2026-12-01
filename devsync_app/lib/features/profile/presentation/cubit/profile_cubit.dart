import 'package:devsync/core/network/api_client.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devsync/core/services/github_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileStates> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GithubService _githubService = GithubService();

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _profileSubscription;

  final Set<String> _attemptedGithubSyncs = {};

  ProfileCubit() : super(ProfileInitialState());

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  bool _isActive(String uid) => !isClosed && _auth.currentUser?.uid == uid;

  Future<void> loadProfile() async {
    await _profileSubscription?.cancel();

    if (isClosed) return;

    final user = _auth.currentUser;

    if (user == null) {
      emit(ProfileErrorState('No user logged in'));
      return;
    }

    final uid = user.uid;

    emit(ProfileLoadingState());

    _profileSubscription = _users
        .doc(uid)
        .snapshots()
        .listen(
          (snapshot) {
            if (!_isActive(uid)) return;

            final data = snapshot.data();

            if (data == null) {
              emit(ProfileErrorState('User data not found'));
              return;
            }

            emit(ProfileSuccessState(data));

            final githubUsername =
                data['githubUsername']?.toString().trim() ?? '';

            final skills = _readSkills(data['skills']);

            final syncKey = '$uid:$githubUsername';

            if (githubUsername.isNotEmpty &&
                skills.isEmpty &&
                _attemptedGithubSyncs.add(syncKey)) {
              unawaited(_syncGithub(uid, githubUsername));
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            developer.log(
              'Profile stream failed',
              name: 'DevSync.Profile',
              error: error,
              stackTrace: stackTrace,
            );

            if (_isActive(uid)) {
              emit(ProfileErrorState('Unable to load your profile.'));
            }
          },
        );
  }

  List<String> _readSkills(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<String>()
        .map((skill) => skill.trim())
        .where((skill) => skill.isNotEmpty)
        .toList();
  }

  List<String> _mergeSkills(List<String> existing, List<String> incoming) {
    final result = <String, String>{};

    for (final skill in [...existing, ...incoming]) {
      final value = skill.trim();

      if (value.isNotEmpty) {
        result.putIfAbsent(value.toLowerCase(), () => value);
      }
    }

    return result.values.toList();
  }

  Future<void> _syncGithub(String uid, String username) async {
    try {
      final data = await _githubService.fetchUserGithubData(username);

      if (!_isActive(uid)) return;

      final reference = _users.doc(uid);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(reference);
        final currentData = snapshot.data();

        if (currentData == null ||
            !_isActive(uid) ||
            currentData['githubUsername'] != username) {
          return;
        }

        transaction.update(reference, {
          'skills': _mergeSkills(
            _readSkills(currentData['skills']),
            _readSkills(data['skills']),
          ),
          'repositories': data['repositories'] ?? [],
          'githubSyncedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (error, stackTrace) {
      developer.log(
        'Automatic GitHub sync failed',
        name: 'DevSync.Profile',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _refreshPublicProfile(String uid) async {
    if (!_isActive(uid) || _auth.currentUser?.emailVerified != true) return;
    try {
      // The backend only refreshes an existing public profile.
      await ApiClient().post('/api/profile/refresh', body: {});
    } catch (_) {
      developer.log(
        'Public profile refresh failed; retry with Update public profile.',
        name: 'DevSync.Profile',
      );
    }
  }

  Future<bool> saveProfileData({
    required String bio,
    required String level,
    required List<String> skills,
    String? githubUsername,
  }) async {
    final user = _auth.currentUser;

    if (user == null || isClosed) return false;

    final uid = user.uid;

    try {
      final reference = _users.doc(uid);
      final snapshot = await reference.get();
      final currentData = snapshot.data();

      if (currentData == null) {
        return false;
      }

      final updates = <String, dynamic>{
        'bio': bio.trim(),
        'level': level,
        'skills': _mergeSkills([], skills),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (githubUsername != null) {
        final username = githubUsername.trim();

        if (username.isEmpty) return false;

        if (username != currentData['githubUsername']) {
          final githubData = await _githubService.fetchUserGithubData(username);

          updates.addAll({
            'githubUsername': username,
            'skills': _mergeSkills(skills, _readSkills(githubData['skills'])),
            'repositories': githubData['repositories'] ?? [],
            'githubSyncedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      if (!_isActive(uid)) return false;

      await reference.update(updates);
      await _refreshPublicProfile(uid);

      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Profile save failed',
        name: 'DevSync.Profile',
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }
  }

  Future<bool> uploadProfileImage(Uint8List imageBytes) async {
    final user = _auth.currentUser;

    if (user == null || isClosed || imageBytes.isEmpty) {
      return false;
    }

    if (imageBytes.lengthInBytes > 300 * 1024) {
      return false;
    }

    try {
      await _users.doc(user.uid).update({
        'photoBase64': base64Encode(imageBytes),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await _refreshPublicProfile(user.uid);

      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Profile image upload failed',
        name: 'DevSync.Profile',
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }
  }

  Future<bool> fetchAndSaveGithubSkills(String username) async {
    final user = _auth.currentUser;

    if (user == null || isClosed) return false;

    final uid = user.uid;
    final value = username.trim();

    if (value.isEmpty) return false;

    try {
      final data = await _githubService.fetchUserGithubData(value);

      if (!_isActive(uid)) return false;

      final reference = _users.doc(uid);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(reference);
        final currentData = snapshot.data();

        if (currentData == null || !_isActive(uid)) {
          throw StateError('Profile unavailable');
        }

        transaction.update(reference, {
          'githubUsername': value,
          'skills': _mergeSkills(
            _readSkills(currentData['skills']),
            _readSkills(data['skills']),
          ),
          'repositories': data['repositories'] ?? [],
          'githubSyncedAt': FieldValue.serverTimestamp(),
        });
      });

      await _refreshPublicProfile(uid);
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'GitHub sync failed',
        name: 'DevSync.Profile',
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }
  }

  @override
  Future<void> close() async {
    await _profileSubscription?.cancel();
    await super.close();
  }
}
