
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../projects/data/models/discovery_project.dart';
import '../models/saved_project_model.dart';

class SavedProjectsRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  SavedProjectsRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;

    if (user == null || !user.emailVerified) {
      throw StateError('Verified account required.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>>
      _collection(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('savedProjects');
  }

  Stream<List<SavedProjectModel>> watchSavedProjects() {
    final uid = _uid;

    return _collection(uid)
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      if (_auth.currentUser?.uid != uid) {
        throw StateError('Authentication session changed.');
      }

      return snapshot.docs
          .map(
            (doc) => SavedProjectModel.fromMap(
              doc.id,
              doc.data(),
            ),
          )
          .toList();
    });
  }

  Stream<bool> watchIsSaved(
    DiscoveryProject project,
  ) {
    final uid = _uid;

    final id = SavedProjectModel.documentId(
      project.uniqueKey,
    );

    return _collection(uid)
        .doc(id)
        .snapshots()
        .map((snapshot) {
      if (_auth.currentUser?.uid != uid) {
        throw StateError('Authentication session changed.');
      }

      return snapshot.exists;
    });
  }

  Future<void> saveProject(
    DiscoveryProject project,
  ) async {
    final uid = _uid;

    if (project.projectId.trim().isEmpty ||
        project.projectId.length > 200 ||
        project.title.trim().isEmpty) {
      throw ArgumentError('Invalid project.');
    }

    final id = SavedProjectModel.documentId(
      project.uniqueKey,
    );

    final ref = _collection(uid).doc(id);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);

      if (_auth.currentUser?.uid != uid) {
        throw StateError('Authentication session changed.');
      }

      if (!snapshot.exists) {
        transaction.set(
          ref,
          SavedProjectModel.toMap(project),
        );
      }
    });
  }

  Future<void> removeProject(
    String uniqueKey,
  ) async {
    final uid = _uid;

    final id = SavedProjectModel.documentId(
      uniqueKey,
    );

    await _collection(uid).doc(id).delete();
  }
}
