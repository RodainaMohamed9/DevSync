
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/request_model.dart';
import '../../data/repositories/requests_repository.dart';
import 'requests_state.dart';

class RequestsCubit extends Cubit<RequestsStates> {
  final RequestsRepository repository;
  final FirebaseAuth auth;

  StreamSubscription<List<CollaborationRequest>>?
  incomingSubscription;

  StreamSubscription<List<CollaborationRequest>>?
  sentSubscription;

  List<CollaborationRequest> incomingRequests = [];
  List<CollaborationRequest> sentRequests = [];

  Set<String> pendingOperations = {};

  bool incomingLoaded = false;
  bool sentLoaded = false;

  bool incomingFailed = false;
  bool sentFailed = false;

  String? activeUid;
  int requestVersion = 0;

  RequestsCubit({
    RequestsRepository? repository,
    FirebaseAuth? auth,
  })  : repository = repository ?? RequestsRepository(),
        auth = auth ?? FirebaseAuth.instance,
        super(RequestsInitialState());

  Future<void> loadRequests() async {
    if (isClosed) return;

    int version = ++requestVersion;
    User? user = auth.currentUser;

    activeUid = null;

    emit(RequestsLoadingState());

    await _cancelSubscriptions();

    if (isClosed || version != requestVersion) return;

    if (user == null || !user.emailVerified) {
      emit(RequestsErrorState('Verified account required.'));
      return;
    }

    String uid = user.uid;

    if (auth.currentUser?.uid != uid) return;

    activeUid = uid;

    _resetRequestData();

    try {
      incomingSubscription =
          repository.watchIncomingRequests().listen(
                (requests) {
              if (!_isActive(uid, version)) return;

              incomingRequests = requests;
              incomingLoaded = true;
              incomingFailed = false;

              _emitSuccess();
            },
            onError: (Object error) {
              if (!_isActive(uid, version)) return;

              incomingLoaded = true;
              incomingFailed = true;

              _emitSuccess();
            },
          );

      sentSubscription = repository.watchSentRequests().listen(
            (requests) {
          if (!_isActive(uid, version)) return;

          sentRequests = requests;
          sentLoaded = true;
          sentFailed = false;

          _emitSuccess();
        },
        onError: (Object error) {
          if (!_isActive(uid, version)) return;

          sentLoaded = true;
          sentFailed = true;

          _emitSuccess();
        },
      );
    } catch (e) {
      if (!_isActive(uid, version)) return;

      emit(RequestsErrorState(
        'Unable to load collaboration requests.',
      ));
    }
  }

  void _resetRequestData() {
    incomingRequests = [];
    sentRequests = [];

    pendingOperations = {};

    incomingLoaded = false;
    sentLoaded = false;

    incomingFailed = false;
    sentFailed = false;
  }

  void _emitSuccess({
    String? message,
    bool failed = false,
  }) {
    if (isClosed || !incomingLoaded || !sentLoaded) return;

    if (incomingFailed && sentFailed) {
      emit(RequestsErrorState(
        'Unable to load collaboration requests.',
      ));
      return;
    }

    emit(RequestsSuccessState(
      incomingRequests: List.unmodifiable(incomingRequests),
      sentRequests: List.unmodifiable(sentRequests),
      pendingOperations: Set.unmodifiable(pendingOperations),
      incomingFailed: incomingFailed,
      sentFailed: sentFailed,
      operationMessage: message,
      operationFailed: failed,
    ));
  }

  bool _isActive(String uid, int version) {
    return !isClosed &&
        requestVersion == version &&
        activeUid == uid &&
        auth.currentUser?.uid == uid;
  }

  Future<bool> sendRequest({
    required String projectId,
    String? receiverId,
    String? projectTitle,
  }) async {
    String? uid = auth.currentUser?.uid;

    if (uid == null || isClosed) return false;

    String operationKey = 'send:$uid:$projectId';

    if (!pendingOperations.add(operationKey)) return false;

    _emitSuccess();

    String? message;
    bool failed = false;

    try {
      await repository.sendRequest(
        projectId: projectId,
      );

      message = 'Collaboration request sent.';

      return true;
    } on ApiException catch (error) {
      failed = true;
      message = error.message;

      return false;
    } catch (e) {
      failed = true;
      message = 'Unable to send collaboration request.';

      return false;
    } finally {
      pendingOperations.remove(operationKey);

      if (!isClosed && auth.currentUser?.uid == uid) {
        _emitSuccess(
          message: message,
          failed: failed,
        );
      }
    }
  }

  Future<bool> updateRequestStatus(
      String requestId,
      String newStatus,
      ) async {
    String? uid = auth.currentUser?.uid;

    if (uid == null || isClosed) return false;

    String operationKey = 'update:$requestId';

    if (!pendingOperations.add(operationKey)) return false;

    _emitSuccess();

    String? message;
    bool failed = false;

    try {
      await repository.updateRequestStatus(
        requestId: requestId,
        status: newStatus,
      );

      message = newStatus == 'accepted'
          ? 'Request accepted.'
          : 'Request declined.';

      return true;
    } on ApiException catch (error) {
      failed = true;
      message = error.message;

      return false;
    } catch (e) {
      failed = true;
      message = 'Unable to update request status.';

      return false;
    } finally {
      pendingOperations.remove(operationKey);

      if (!isClosed && auth.currentUser?.uid == uid) {
        _emitSuccess(
          message: message,
          failed: failed,
        );
      }
    }
  }

  Future<void> _cancelSubscriptions() async {
    await incomingSubscription?.cancel();
    await sentSubscription?.cancel();

    incomingSubscription = null;
    sentSubscription = null;
  }

  @override
  Future<void> close() async {
    requestVersion++;
    activeUid = null;

    await _cancelSubscriptions();

    return super.close();
  }
}
