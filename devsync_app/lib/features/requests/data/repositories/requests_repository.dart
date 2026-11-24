
import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/notification_api.dart';

import '../models/request_model.dart';

class RequestsRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final ApiClient _apiClient;
  final NotificationApi _notificationApi;

  RequestsRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    ApiClient? apiClient,
    NotificationApi? notificationApi,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _apiClient = apiClient ?? ApiClient(),
        _notificationApi =
            notificationApi ?? NotificationApi();

  String get _uid {
    final user = _auth.currentUser;

    if (user == null || !user.emailVerified) {
      throw StateError('Verified account required.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>>
      get _requests =>
          _firestore.collection('requests');

  Stream<List<CollaborationRequest>>
      watchIncomingRequests() {
    final uid = _uid;

    return _requests
        .where('receiverId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      if (_auth.currentUser?.uid != uid) {
        throw StateError(
          'Authentication session changed.',
        );
      }

      return snapshot.docs
          .map(
            (doc) => CollaborationRequest.fromMap(
              doc.data(),
              doc.id,
            ),
          )
          .toList();
    });
  }

  Stream<List<CollaborationRequest>>
      watchSentRequests() {
    final uid = _uid;

    return _requests
        .where('senderId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      if (_auth.currentUser?.uid != uid) {
        throw StateError(
          'Authentication session changed.',
        );
      }

      return snapshot.docs
          .map(
            (doc) => CollaborationRequest.fromMap(
              doc.data(),
              doc.id,
            ),
          )
          .toList();
    });
  }

  Future<String> sendRequest({
    required String projectId,
  }) async {
    final uid = _uid;

    if (projectId.trim().isEmpty ||
        projectId.contains('/') ||
        projectId.length > 200) {
      throw ArgumentError('Invalid project ID.');
    }

    final response = await _apiClient.post(
      '/api/requests',
      body: {
        'projectId': projectId,
      },
    );

    final requestId = response['requestId'];

    if (response['success'] != true ||
        requestId is! String ||
        requestId.isEmpty) {
      throw StateError(
        'Invalid request response.',
      );
    }

    if (_auth.currentUser?.uid == uid) {
      unawaited(
        _notify(
          requestId,
          RequestNotificationEvent.created,
        ),
      );
    }

    return requestId;
  }

  Future<void> updateRequestStatus({
    required String requestId,
    required String status,
  }) async {
    final uid = _uid;

    if (requestId.trim().isEmpty ||
        requestId.contains('/')) {
      throw ArgumentError('Invalid request ID.');
    }

    if (!['accepted', 'declined'].contains(status)) {
      throw ArgumentError('Invalid request status.');
    }

    final response = await _apiClient.post(
      '/api/requests/$requestId/status',
      body: {
        'status': status,
      },
    );

    if (response['success'] != true) {
      throw StateError(
        'Unable to update request.',
      );
    }

    if (_auth.currentUser?.uid == uid) {
      unawaited(
        _notify(
          requestId,
          status == 'accepted'
              ? RequestNotificationEvent.accepted
              : RequestNotificationEvent.declined,
        ),
      );
    }
  }

  Future<void> _notify(
    String requestId,
    RequestNotificationEvent event,
  ) async {
    try {
      await _notificationApi.notifyRequestEvent(
        requestId: requestId,
        event: event,
      );
    } catch (error) {
      developer.log(
        'Request saved but notification delivery failed.',
        name: 'RequestsRepository',
        error: error,
      );
    }
  }
}
