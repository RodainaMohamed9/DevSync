import 'package:devsync/features/auth/data/models/user_model.dart';
import 'package:devsync/features/auth/data/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository = AuthRepository();

  AuthCubit() : super(AuthInitial());

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String username,
    required String githubUsername,
  }) async {
    emit(AuthLoading());
    final error = await _repository.signUpWithEmail(
      email: email,
      password: password,
      name: name,
      username: username,
      githubUsername: githubUsername,
    );
    if (error != null) {
      emit(AuthError(error));
    } else {
      final otpSent = await _repository.sendPasswordResetOtp(email);
      if (otpSent) {
        emit(AuthOtpSent(email));
      } else {
        emit(const AuthError('Account created but failed to send OTP. Try logging in.'));
      }
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(AuthLoading());
    final error = await _repository.signInWithEmail(email: email, password: password);
    if (error != null) {
      emit(AuthError(error));
    } else {
      emit(const AuthSuccess('Logged in successfully'));
    }
  }

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    final error = await _repository.signInWithGoogle();
    if (error != null) {
      emit(AuthError(error));
    } else {
      _checkProfileCompleteness();
    }
  }

  Future<void> signInWithGithub() async {
    emit(AuthLoading());
    final error = await _repository.signInWithGithub();
    if (error != null) {
      emit(AuthError(error));
    } else {
      _checkProfileCompleteness();
    }
  }

  Future<void> sendOtpForPasswordReset(String email) async {
    emit(AuthLoading());
    final exists = await _repository.doesAccountExist(email);
    if (!exists) {
      emit(const AuthError('No account found with this email.'));
      return;
    }
    final sent = await _repository.sendPasswordResetOtp(email);
    if (sent) {
      emit(AuthOtpSent(email));
    } else {
      emit(const AuthError('Failed to send OTP. Please try again.'));
    }
  }

  Future<void> verifyOtp(String email, String otp, {required bool isForPasswordReset}) async {
    emit(AuthLoading());
    final isValid = await _repository.verifyPasswordResetOtp(email, otp);
    
    if (!isValid) {
      emit(const AuthError('Invalid or expired OTP.'));
      return;
    }

    if (isForPasswordReset) {
      emit(AuthOtpVerified(email));
    } else {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'isVerified': true,
        });
      }
 emit(const AuthSuccess('Email verified successfully!'));
    }
  }

  Future<void> resetPassword(String email, String newPassword) async {
    emit(AuthLoading());
    final message = await _repository.resetPassword(email, newPassword);
    if (message != null && message.contains('link has been sent')) {
      emit(AuthSuccess(message));
    } else {
      emit(AuthError(message ?? 'Failed to reset password.'));
    }
  }

  Future<void> _checkProfileCompleteness() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final data = await _repository.getUserData(user.uid); 
      if (data != null) {
        final isComplete = data['isProfileComplete'] ?? false;
        if (!isComplete) {
          emit(AuthProfileIncomplete(UserModel.fromMap(data)));
        } else {
          emit(const AuthSuccess('Logged in successfully'));
        }
      } else {
        emit(const AuthError('User data not found. Please try again.'));
      }
    }
  }
}