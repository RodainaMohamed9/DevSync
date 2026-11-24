
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../projects/data/models/discovery_project.dart';

import '../../models/recommendation_model.dart';
import '../../models/recommendation_result.dart';

class FeedbackRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FeedbackRepository({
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

  DocumentReference<Map<String, dynamic>> _reference({
    required String uid,
    required String uniqueKey,
    required String promptVersion,
    required RecommendationSource source,
  }) {
    final id = Uri.encodeComponent(
      '$uniqueKey|$promptVersion|${source.name}',
    );

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('recommendationFeedback')
        .doc(id);
  }

  Future<void> submitFeedback({
    required DiscoveryProject project,
    required Recommendation recommendation,
    required RecommendationResult result,
    required bool liked,
  }) async {
    final uid = _uid;

    if (recommendation.projectId != project.uniqueKey ||
        result.promptVersion.isEmpty ||
        result.promptVersion.length > 100 ||
        result.source == RecommendationSource.none ||
        recommendation.score < 0 ||
        recommendation.score > 100 ||
        !result.recommendations.any(
          (item) =>
              item.projectId == recommendation.projectId &&
              item.score == recommendation.score,
        )) {
      throw ArgumentError('Invalid recommendation.');
    }

    final ref = _reference(
      uid: uid,
      uniqueKey: project.uniqueKey,
      promptVersion: result.promptVersion,
      source: result.source,
    );

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);

      if (_auth.currentUser?.uid != uid) {
        throw StateError('Authentication session changed.');
      }

      final data = {
        'userId': uid,
        'projectId': project.projectId,
        'projectSource': project.source.name,
        'recommendationSource': result.source.name,
        'promptVersion': result.promptVersion,
        'score': recommendation.score,
        'liked': liked,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (snapshot.exists) {
        transaction.update(ref, data);
      } else {
        transaction.set(ref, {
          ...data,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  Stream<bool?> watchFeedback({
    required DiscoveryProject project,
    required RecommendationResult result,
  }) {
    final uid = _uid;

    return _reference(
      uid: uid,
      uniqueKey: project.uniqueKey,
      promptVersion: result.promptVersion,
      source: result.source,
    ).snapshots().map((snapshot) {
      if (_auth.currentUser?.uid != uid) {
        throw StateError('Authentication session changed.');
      }

      final liked = snapshot.data()?['liked'];

      return liked is bool ? liked : null;
    });
  }

  Future<void> removeFeedback({
    required DiscoveryProject project,
    required RecommendationResult result,
  }) async {
    final uid = _uid;

    await _reference(
      uid: uid,
      uniqueKey: project.uniqueKey,
      promptVersion: result.promptVersion,
      source: result.source,
    ).delete();
  }
}
