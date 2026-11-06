import 'package:devsync/features/requests/data/models/request_model.dart';
import 'package:equatable/equatable.dart';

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

  const RequestsLoaded({
    required this.incomingRequests,
    required this.sentRequests,
  });

  @override
  List<Object?> get props => [incomingRequests, sentRequests];
}

class RequestsError extends RequestsState {
  final String message;
  const RequestsError(this.message);
  @override
  List<Object?> get props => [message];
}
