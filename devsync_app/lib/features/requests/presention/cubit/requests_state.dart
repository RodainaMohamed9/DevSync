
import 'package:equatable/equatable.dart';

import '../../data/models/request_model.dart';

abstract class RequestsState extends Equatable {
  const RequestsState();

  @override
  List<Object?> get props => [];
}

class RequestsInitial extends RequestsState {}

class RequestsLoading extends RequestsState {}

class RequestsLoaded extends RequestsState {
  final List<CollaborationRequest> incomingRequests;
  final List<CollaborationRequest> sentRequests;

  final Set<String> pendingOperations;

  final String? operationMessage;
  final bool operationFailed;

  const RequestsLoaded({
    required this.incomingRequests,
    required this.sentRequests,
    this.pendingOperations = const {},
    this.operationMessage,
    this.operationFailed = false,
  });

  bool isProcessing(String requestId) {
    return pendingOperations.contains(
      'update:$requestId',
    );
  }

  @override
  List<Object?> get props => [
        incomingRequests,
        sentRequests,
        pendingOperations,
        operationMessage,
        operationFailed,
      ];
}

class RequestsError extends RequestsState {
  final String message;

  const RequestsError(this.message);

  @override
  List<Object?> get props => [message];
}
