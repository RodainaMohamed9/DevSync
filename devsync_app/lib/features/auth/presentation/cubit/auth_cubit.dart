import 'package:devsync/features/auth/data/models/user_model.dart';
import 'package:devsync/features/auth/data/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit({AuthRepository? repository})
    : _repository = repository ?? AuthRepository(),
      super(const AuthInitial());

  bool get isLoading => state is AuthLoading;

  void _emitSafely(AuthState nextState) {
    if (!isClosed) {
      emit(nextState);
    }
  }

  Future<void> _execute(
    Future<String?> Function() action, {
    Future<void> Function()? onSuccess,
  }) async {
    if (isLoading) return;

    _emitSafely(const AuthLoading());

    try {
      final error = await action();

      if (error != null) {
        _emitSafely(AuthError(error));
        return;
      }

      if (onSuccess != null) {
        await onSuccess();
      } else {
        _emitSafely(const AuthSuccess('Success'));
      }
    } catch (_) {
      _emitSafely(const AuthError('Something went wrong. Please try again.'));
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
      () => _repository.signUpWithEmail(
        email: email,
        password: password,
        name: name,
        username: username,
        githubUsername: githubUsername,
      ),
      onSuccess: () async {
        final error = await _repository.sendEmailVerification();

        if (error != null) {
          _emitSafely(AuthError(error));
          return;
        }

        _emitSafely(AuthVerificationRequired(email));
      },
    );
  }

  // EMAIL LOGIN

  Future<void> signIn(String email, String password) async {
    await _execute(
      () => _repository.signInWithEmail(email: email, password: password),
      onSuccess: _checkProfile,
    );
  }

  // GOOGLE

  Future<void> signInWithGoogle() async {
    await _execute(_repository.signInWithGoogle, onSuccess: _checkProfile);
  }

  // GITHUB

  Future<void> signInWithGithub() async {
    await _execute(_repository.signInWithGithub, onSuccess: _checkProfile);
  }

  // PROFILE

  Future<void> _checkProfile() async {
    final user = _repository.currentUser;

    if (user == null) {
      _emitSafely(const AuthError('Please sign in again.'));
      return;
    }

    final data = await _repository.getUserData(user.uid);

    if (data == null) {
      _emitSafely(const AuthError('Unable to load your profile.'));
      return;
    }

    final profile = UserModel.fromMap(data);

    if (profile.needsProfileCompletion) {
      _emitSafely(AuthProfileIncomplete(profile));
      return;
    }

    if (!user.emailVerified) {
      _emitSafely(AuthVerificationRequired(user.email ?? ''));
      return;
    }

    _emitSafely(const AuthSuccess('Signed in successfully'));
  }

  Future<void> completeProfile({
    required String name,
    required String username,
    required String githubUsername,
  }) async {
    await _execute(
      () => _repository.completeProfile(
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
      _repository.sendEmailVerification,
      onSuccess: () async {
        _emitSafely(const AuthSuccess('Verification email sent.'));
      },
    );
  }

  Future<void> checkEmailVerification() async {
    if (isLoading) return;

    _emitSafely(const AuthLoading());

    try {
      final verified = await _repository.refreshEmailVerification();

      if (!verified) {
        _emitSafely(const AuthError('Your email is not verified yet.'));
        return;
      }

      await _checkProfile();
    } catch (_) {
      _emitSafely(const AuthError('Unable to verify your email.'));
    }
  }

  // PASSWORD RESET

  Future<void> sendPasswordResetEmail(String email) async {
    await _execute(
      () => _repository.sendPasswordResetEmail(email),
      onSuccess: () async {
        _emitSafely(AuthPasswordResetSent(email));
      },
    );
  }

  // SIGN OUT

  Future<void> signOut() async {
    if (isLoading) return;

    _emitSafely(const AuthLoading());

    try {
      await _repository.signOut();

      _emitSafely(const AuthInitial());
    } catch (_) {
      _emitSafely(const AuthError('Unable to sign out.'));
    }
  }

  void resetState() {
    if (!isLoading) {
      _emitSafely(const AuthInitial());
    }
  }
}
