
import 'package:devsync/features/auth/data/models/user_model.dart';

abstract class AuthStates {}

class AuthInitialState extends AuthStates {}

class AuthLoadingState extends AuthStates {}

class AuthSuccessState extends AuthStates {
  final String message;

  AuthSuccessState(this.message);
}

class AuthErrorState extends AuthStates {
  final String message;

  AuthErrorState(this.message);
}

class AuthProfileIncompleteState extends AuthStates {
  final UserModel user;

  AuthProfileIncompleteState(this.user);
}

class AuthVerificationRequiredState extends AuthStates {
  final String email;

  AuthVerificationRequiredState(this.email);
}

class AuthPasswordResetSentState extends AuthStates {
  final String email;

  AuthPasswordResetSentState(this.email);
}
