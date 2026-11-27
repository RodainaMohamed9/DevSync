
import 'package:devsync/features/auth/data/models/user_model.dart';
import 'package:devsync/features/auth/data/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthStates> {
  final AuthRepository repository;

  AuthCubit({AuthRepository? repository})
      : repository = repository ?? AuthRepository(),
        super(AuthInitialState());

  int requestVersion = 0;

  bool get isLoading => state is AuthLoadingState;

  void _emitSafely(AuthStates nextState) {
    if (!isClosed) {
      emit(nextState);
    }
  }

  bool _isActive(int version) {
    return !isClosed && requestVersion == version;
  }

  Future<void> _execute(
      Future<String?> Function() action, {
        Future<void> Function(int version)? onSuccess,
      }) async {
    if (isClosed || isLoading) return;

    int version = ++requestVersion;

    _emitSafely(AuthLoadingState());

    try {
      final error = await action();

      if (!_isActive(version)) return;

      if (error != null) {
        _emitSafely(AuthErrorState(error));
        return;
      }

      if (onSuccess != null) {
        await onSuccess(version);
      } else {
        _emitSafely(AuthSuccessState('Success'));
      }
    } catch (e) {
      if (!_isActive(version)) return;

      _emitSafely(
        AuthErrorState('Something went wrong. Please try again.'),
      );
    }
  }

  // EMAIL SIGN UP

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String username,
    required String githubUsername,
  }) async {
    await _execute(
          () => repository.signUpWithEmail(
        email: email,
        password: password,
        name: name,
        username: username,
        githubUsername: githubUsername,
      ),
      onSuccess: (version) async {
        final error = await repository.sendEmailVerification();

        if (!_isActive(version)) return;

        if (error != null) {
          _emitSafely(AuthErrorState(error));
          return;
        }

        _emitSafely(AuthVerificationRequiredState(email));
      },
    );
  }

  // EMAIL LOGIN

  Future<void> signIn(String email, String password) async {
    await _execute(
          () => repository.signInWithEmail(
        email: email,
        password: password,
      ),
      onSuccess: _checkProfile,
    );
  }

  // GOOGLE

  Future<void> signInWithGoogle() async {
    await _execute(
      repository.signInWithGoogle,
      onSuccess: _checkProfile,
    );
  }

  // GITHUB

  Future<void> signInWithGithub() async {
    await _execute(
      repository.signInWithGithub,
      onSuccess: _checkProfile,
    );
  }

  // PROFILE

  Future<void> _checkProfile(int version) async {
    if (!_isActive(version)) return;

    final user = repository.currentUser;

    if (user == null) {
      _emitSafely(AuthErrorState('Please sign in again.'));
      return;
    }

    final data = await repository.getUserData(user.uid);

    if (!_isActive(version)) return;

    if (data == null) {
      _emitSafely(AuthErrorState('Unable to load your profile.'));
      return;
    }

    final profile = UserModel.fromMap(data);

    if (profile.needsProfileCompletion) {
      _emitSafely(AuthProfileIncompleteState(profile));
      return;
    }

    if (!user.emailVerified) {
      _emitSafely(
        AuthVerificationRequiredState(user.email ?? ''),
      );
      return;
    }

    _emitSafely(
      AuthSuccessState('Signed in successfully'),
    );
  }

  Future<void> completeProfile({
    required String name,
    required String username,
    required String githubUsername,
  }) async {
    await _execute(
          () => repository.completeProfile(
        name: name,
        username: username,
        githubUsername: githubUsername,
      ),
      onSuccess: _checkProfile,
    );
  }

  // EMAIL VERIFICATION

  Future<void> resendVerificationEmail() async {
    await _execute(
      repository.sendEmailVerification,
      onSuccess: (version) async {
        if (!_isActive(version)) return;

        _emitSafely(
          AuthSuccessState('Verification email sent.'),
        );
      },
    );
  }

  Future<void> checkEmailVerification() async {
    if (isClosed || isLoading) return;

    int version = ++requestVersion;

    _emitSafely(AuthLoadingState());

    try {
      final verified = await repository.refreshEmailVerification();

      if (!_isActive(version)) return;

      if (!verified) {
        _emitSafely(
          AuthErrorState('Your email is not verified yet.'),
        );
        return;
      }

      await _checkProfile(version);
    } catch (e) {
      if (!_isActive(version)) return;

      _emitSafely(
        AuthErrorState('Unable to verify your email.'),
      );
    }
  }

  // PASSWORD RESET

  Future<void> sendPasswordResetEmail(String email) async {
    await _execute(
          () => repository.sendPasswordResetEmail(email),
      onSuccess: (version) async {
        if (!_isActive(version)) return;

        _emitSafely(
          AuthPasswordResetSentState(email),
        );
      },
    );
  }

  // SIGN OUT

  Future<void> signOut() async {
    if (isClosed || isLoading) return;

    int version = ++requestVersion;

    _emitSafely(AuthLoadingState());

    try {
      await repository.signOut();

      if (!_isActive(version)) return;

      _emitSafely(AuthInitialState());
    } catch (e) {
      if (!_isActive(version)) return;

      _emitSafely(
        AuthErrorState('Unable to sign out.'),
      );
    }
  }

  // RESET STATE

  void resetState() {
    if (isClosed || isLoading) return;

    requestVersion++;

    _emitSafely(AuthInitialState());
  }

  @override
  Future<void> close() {
    requestVersion++;
    return super.close();
  }
}
