
import '../../data/models/request_model.dart';

abstract class RequestsStates {}

class RequestsInitialState extends RequestsStates {}

class RequestsLoadingState extends RequestsStates {}

class RequestsSuccessState extends RequestsStates {
  final List<CollaborationRequest> incomingRequests;
  final List<CollaborationRequest> sentRequests;
  final Set<String> pendingOperations;
  final bool incomingFailed;
  final bool sentFailed;
  final String? operationMessage;
  final bool operationFailed;

  RequestsSuccessState({
    required this.incomingRequests,
    required this.sentRequests,
    this.pendingOperations = const {},
    this.incomingFailed = false,
    this.sentFailed = false,
    this.operationMessage,
    this.operationFailed = false,
  });

  bool get isEmpty =>
      incomingRequests.isEmpty && sentRequests.isEmpty;

  bool isProcessing(String requestId) {
    return pendingOperations.contains('update:$requestId');
  }
}

class RequestsErrorState extends RequestsStates {
  final String errorMessage;

  RequestsErrorState(this.errorMessage);
}
