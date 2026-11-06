import 'package:devsync/features/requests/data/models/request_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'requests_state.dart';

class RequestsCubit extends Cubit<RequestsState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  RequestsCubit() : super(RequestsInitial());

  void loadRequests() {
    final user = _auth.currentUser;
    if (user == null) return;

    emit(RequestsLoading());

    // Listen to Incoming Requests
    _firestore
        .collection('requests')
        .where('receiverId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((incomingSnapshot) {
          // Listen to Sent Requests
          _firestore
              .collection('requests')
              .where('senderId', isEqualTo: user.uid)
              .orderBy('createdAt', descending: true)
              .snapshots()
              .listen((sentSnapshot) {
                final incomingList = incomingSnapshot.docs
                    .map(
                      (doc) => CollaborationRequest.fromMap(doc.data(), doc.id),
                    )
                    .toList();

                final sentList = sentSnapshot.docs
                    .map(
                      (doc) => CollaborationRequest.fromMap(doc.data(), doc.id),
                    )
                    .toList();

                emit(
                  RequestsLoaded(
                    incomingRequests: incomingList,
                    sentRequests: sentList,
                  ),
                );
              });
        });
  }

  Future<void> sendRequest({
    required String receiverId,
    required String projectId,
    required String projectTitle,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Check if request already exists
      final existing = await _firestore
          .collection('requests')
          .where('senderId', isEqualTo: user.uid)
          .where('projectId', isEqualTo: projectId)
          .where('status', whereIn: ['pending', 'accepted'])
          .get();

      if (existing.docs.isNotEmpty) {
        emit(
          const RequestsError(
            'You have already sent a request for this project.',
          ),
        );
        return;
      }

      // Send Request
      final request = CollaborationRequest(
        requestId: '',
        senderId: user.uid,
        senderName: user.displayName ?? 'Developer',
        receiverId: receiverId,
        projectId: projectId,
        projectTitle: projectTitle,
        status: 'pending',
      );

      await _firestore.collection('requests').add(request.toMap());
    } catch (e) {
      emit(RequestsError('Failed to send request: $e'));
    }
  }

  Future<void> updateRequestStatus(String requestId, String newStatus) async {
    try {
      await _firestore.collection('requests').doc(requestId).update({
        'status': newStatus,
      });
    } catch (e) {
      emit(RequestsError('Failed to update status: $e'));
    }
  }
}
