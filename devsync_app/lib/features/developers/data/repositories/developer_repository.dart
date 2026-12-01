import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/public_developer_model.dart';
import '../../../../core/network/api_client.dart';

class DeveloperRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  DeveloperRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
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

  void _checkAuthentication(String uid) {
    if (_auth.currentUser?.uid != uid) {
      throw StateError('Authentication session changed.');
    }
  }

  Future<void> _setVisibility(bool enabled, {bool? includePhoto}) async {
    final uid = _uid;
    await _auth.currentUser!.getIdToken(true);
    _checkAuthentication(uid);
    final response = await ApiClient().post(
      '/api/profile/visibility',
      body: {'enabled': enabled, 'includePhoto': ?includePhoto},
    );
    _checkAuthentication(uid);
    if (response['ok'] != true || response['enabled'] != enabled) {
      throw StateError('Visibility update was not confirmed.');
    }
  }

  Future<void> publishMyProfile({bool? includePhoto}) =>
      _setVisibility(true, includePhoto: includePhoto);
  Future<void> unpublishMyProfile() => _setVisibility(false);

  Future<List<PublicDeveloperModel>> getDevelopers() async {
    final uid = _uid;

    final snapshot = await _profiles
        .orderBy('updatedAt', descending: true)
        .limit(100)
        .get();

    _checkAuthentication(uid);

    return snapshot.docs
        .where((doc) => doc.id != uid)
        .map((doc) => PublicDeveloperModel.fromMap(doc.id, doc.data()))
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

    return PublicDeveloperModel.fromMap(snapshot.id, data);
  }
}
