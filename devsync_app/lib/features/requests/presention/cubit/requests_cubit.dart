
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';

import '../../data/models/request_model.dart';
import '../../data/repositories/requests_repository.dart';

import 'requests_state.dart';

class RequestsCubit extends Cubit<RequestsState> {
  final RequestsRepository _repository;
  final FirebaseAuth _auth;

  StreamSubscription<List<CollaborationRequest>>?
      _incomingSubscription;

  StreamSubscription<List<CollaborationRequest>>?
      _sentSubscription;

  List<CollaborationRequest> _incomingRequests = [];
  List<CollaborationRequest> _sentRequests = [];

  final Set<String> _pendingOperations = {};

  bool _incomingLoaded = false;
  bool _sentLoaded = false;

  bool _incomingFailed = false;
  bool _sentFailed = false;

  String? _activeUid;
  int _version = 0;

  RequestsCubit({
    RequestsRepository? repository,
    FirebaseAuth? auth,
  })  : _repository =
            repository ?? RequestsRepository(),
        _auth = auth ?? FirebaseAuth.instance,
        super(RequestsInitial());

  bool _isActive(String uid, int version) {
    return !isClosed &&
        _version == version &&
        _activeUid == uid &&
        _auth.currentUser?.uid == uid;
  }

  Future<void> loadRequests() async {
    if (isClosed) return;

    final version = ++_version;
    final user = _auth.currentUser;

    _activeUid = null;

    emit(RequestsLoading());

    await _incomingSubscription?.cancel();
    await _sentSubscription?.cancel();

    if (isClosed || version != _version) return;

    if (user == null ||
        !user.emailVerified ||
        _auth.currentUser?.uid != user.uid) {
      emit(
        const RequestsError(
          'Verified account required.',
        ),
      );
      return;
    }

    final uid = user.uid;

    _activeUid = uid;

    _incomingRequests = [];
    _sentRequests = [];

    _incomingLoaded = false;
    _sentLoaded = false;

    _incomingFailed = false;
    _sentFailed = false;

    try {
      _incomingSubscription =
          _repository.watchIncomingRequests().listen(
        (requests) {
          if (!_isActive(uid, version)) return;

          _incomingRequests = requests;
          _incomingLoaded = true;
          _incomingFailed = false;

          _emitLoadedState();
        },
        onError: (Object error) {
          if (!_isActive(uid, version)) return;

          _incomingFailed = true;

          emit(
            const RequestsError(
              'Unable to load incoming requests.',
            ),
          );
        },
      );

      _sentSubscription =
          _repository.watchSentRequests().listen(
        (requests) {
          if (!_isActive(uid, version)) return;

          _sentRequests = requests;
          _sentLoaded = true;
          _sentFailed = false;

          _emitLoadedState();
        },
        onError: (Object error) {
          if (!_isActive(uid, version)) return;

          _sentFailed = true;

          emit(
            const RequestsError(
              'Unable to load sent requests.',
            ),
          );
        },
      );
    } catch (_) {
      if (!_isActive(uid, version)) return;

      emit(
        const RequestsError(
          'Unable to load collaboration requests.',
        ),
      );
    }
  }

  void _emitLoadedState({
    String? message,
    bool failed = false,
  }) {
    if (isClosed ||
        !_incomingLoaded ||
        !_sentLoaded ||
        _incomingFailed ||
        _sentFailed) {
      return;
    }

    emit(
      RequestsLoaded(
        incomingRequests:
            List.unmodifiable(_incomingRequests),
        sentRequests:
            List.unmodifiable(_sentRequests),
        pendingOperations:
            Set.unmodifiable(_pendingOperations),
        operationMessage: message,
        operationFailed: failed,
      ),
    );
  }

  Future<bool> sendRequest({
    required String projectId,
    String? receiverId,
    String? projectTitle,
  }) async {
    final uid = _auth.currentUser?.uid;

    if (uid == null || isClosed) return false;

    final operationKey = 'send:$uid:$projectId';

    if (!_pendingOperations.add(operationKey)) {
      return false;
    }

    _emitLoadedState();

    String? message;
    bool failed = false;

    try {
      await _repository.sendRequest(
        projectId: projectId,
      );

      message = 'Collaboration request sent.';

      return true;
    } on ApiException catch (error) {
      failed = true;
      message = error.message;

      return false;
    } catch (_) {
      failed = true;
      message = 'Unable to send collaboration request.';

      return false;
    } finally {
      _pendingOperations.remove(operationKey);

      if (!isClosed &&
          _auth.currentUser?.uid == uid) {
        _emitLoadedState(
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
    final uid = _auth.currentUser?.uid;

    if (uid == null || isClosed) return false;

    final operationKey = 'update:$requestId';

    if (!_pendingOperations.add(operationKey)) {
      return false;
    }

    _emitLoadedState();

    String? message;
    bool failed = false;

    try {
      await _repository.updateRequestStatus(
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
    } catch (_) {
      failed = true;
      message = 'Unable to update request status.';

      return false;
    } finally {
      _pendingOperations.remove(operationKey);

      if (!isClosed &&
          _auth.currentUser?.uid == uid) {
        _emitLoadedState(
          message: message,
          failed: failed,
        );
      }
    }
  }

  @override
  Future<void> close() async {
    _version++;
    _activeUid = null;

    await _incomingSubscription?.cancel();
    await _sentSubscription?.cancel();

    return super.close();
  }
}
