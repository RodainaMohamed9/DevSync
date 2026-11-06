import 'package:devsync/features/auth/data/models/user_model.dart';
import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final String message;
  const AuthSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthOtpSent extends AuthState {
  final String email;
  const AuthOtpSent(this.email);
  @override
  List<Object?> get props => [email];
}

class AuthOtpVerified extends AuthState {
  final String email;
  const AuthOtpVerified(this.email);
  @override
  List<Object?> get props => [email];
}

class AuthProfileIncomplete extends AuthState {
  final UserModel user;
  const AuthProfileIncomplete(this.user);
  @override
  List<Object?> get props => [user];
}