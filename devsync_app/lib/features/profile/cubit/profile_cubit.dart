import 'package:devsync/core/services/github_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GithubService _githubService = GithubService();

  ProfileCubit() : super(ProfileInitial());

  void loadProfile() {
    final user = _auth.currentUser;
    if (user == null) {
      emit(const ProfileError('No user logged in'));
      return;
    }

    emit(ProfileLoading());

    _firestore.collection('users').doc(user.uid).snapshots().listen((
      snapshot,
    ) async {
      if (snapshot.exists) {
        final userData = snapshot.data() as Map<String, dynamic>;

        // Auto-fetch GitHub data if username exists but skills are empty
        String githubUsername = userData['githubUsername'] ?? '';
        List skills = userData['skills'] ?? [];

        if (githubUsername.isNotEmpty && skills.isEmpty) {
          try {
            final data = await _githubService.fetchUserGithubData(
              githubUsername,
            );
            final fetchedSkills = data['skills'] as List<String>;
            final fetchedRepos =
                data['repositories'] as List<Map<String, dynamic>>;

            if (fetchedSkills.isNotEmpty || fetchedRepos.isNotEmpty) {
              await _firestore.collection('users').doc(user.uid).set({
                'skills': fetchedSkills,
                'repositories': fetchedRepos,
              }, SetOptions(merge: true));
            }
          } catch (e) {
            print("Auto GitHub fetch failed: $e");
          }
        }

        emit(ProfileLoaded(snapshot.data() as Map<String, dynamic>));
      } else {
        emit(const ProfileError('User data not found'));
      }
    });
  }

  Future<void> saveProfileData({
    required String bio,
    required String level,
    required List<String> skills,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'bio': bio,
        'level': level,
        'skills': skills,
      }, SetOptions(merge: true));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> uploadProfileImage(Uint8List imageBytes) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      String base64String = base64Encode(imageBytes);
      await _firestore.collection('users').doc(user.uid).set({
        'photoBase64': base64String,
      }, SetOptions(merge: true));
    } catch (e) {
      emit(ProfileError('Failed to save image: $e'));
    }
  }

  Future<void> fetchAndSaveGithubSkills(String username) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final data = await _githubService.fetchUserGithubData(username);

      final skills = data['skills'] as List<String>;
      final repositories = data['repositories'] as List<Map<String, dynamic>>;

      // Even if one is empty, we save both
      await _firestore.collection('users').doc(user.uid).set({
        'githubUsername': username,
        'skills': skills,
        'repositories': repositories,
      }, SetOptions(merge: true));
    } catch (e) {
      emit(ProfileError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
