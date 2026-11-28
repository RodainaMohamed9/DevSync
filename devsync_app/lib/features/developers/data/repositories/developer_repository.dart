import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/public_developer_model.dart';

class DeveloperRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  DeveloperRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;

    if (user == null || !user.emailVerified) {
      throw StateError('Verified account required.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _profiles {
    return _firestore.collection('publicProfiles');
  }

  String _getString(dynamic value, int maxLength) {
    if (value is! String) return '';

    final text = value.trim();

    return text.length > maxLength
        ? text.substring(0, maxLength)
        : text;
  }

  String _getPhotoUrl(dynamic value) {
    final url = _getString(value, 1000);
    final uri = Uri.tryParse(url);

    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return '';
    }

    return url;
  }

  void _checkAuthentication(String uid) {
    if (_auth.currentUser?.uid != uid) {
      throw StateError('Authentication session changed.');
    }
  }

  Future<void> publishMyProfile() async {
    final uid = _uid;

    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .get();

    final data = snapshot.data();

    if (data == null) {
      throw StateError('Profile not found.');
    }

    _checkAuthentication(uid);

    final displayName = _getString(data['displayName'], 100);
    final username = _getString(data['username'], 30);

    if (displayName.isEmpty || username.isEmpty) {
      throw StateError('Complete your profile first.');
    }

    final rawSkills = data['skills'];

    final skills = rawSkills is List
        ? rawSkills
        .whereType<String>()
        .map((skill) => _getString(skill, 50))
        .where((skill) => skill.isNotEmpty)
        .toSet()
        .take(50)
        .toList()
        : <String>[];

    final level = _getString(data['level'], 30);

    await _profiles.doc(uid).set({
      'uid': uid,
      'displayName': displayName,
      'username': username,
      'githubUsername': _getString(data['githubUsername'], 100),
      'photoUrl': _getPhotoUrl(data['photoUrl']),
      'bio': _getString(data['bio'], 1000),
      'level': level.isEmpty ? 'Unknown' : level,
      'skills': skills,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unpublishMyProfile() async {
    await _profiles.doc(_uid).delete();
  }

  Future<List<PublicDeveloperModel>> getDevelopers() async {
    final uid = _uid;

    final snapshot = await _profiles
        .orderBy('updatedAt', descending: true)
        .limit(100)
        .get();

    _checkAuthentication(uid);

    return snapshot.docs
        .where((doc) => doc.id != uid)
        .map(
          (doc) => PublicDeveloperModel.fromMap(
        doc.id,
        doc.data(),
      ),
    )
        .where((developer) => developer.displayName.isNotEmpty)
        .toList();
  }

  Future<PublicDeveloperModel?> getDeveloper(String developerId) async {
    final uid = _uid;

    if (developerId.isEmpty || developerId.contains('/')) {
      throw ArgumentError('Invalid developer ID.');
    }

    final snapshot = await _profiles.doc(developerId).get();

    _checkAuthentication(uid);

    final data = snapshot.data();

    if (data == null) return null;

    return PublicDeveloperModel.fromMap(
      snapshot.id,
      data,
    );
  }
}