import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:convert';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<bool> doesAccountExist(String email) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: 'dummy_password_123456');
      return true; 
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return true;
      }
      if (e.code == 'user-not-found') {
        return false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> doesGithubUserExist(String username) async {
    final response = await http.get(Uri.parse('https://api.github.com/users/$username'));
    return response.statusCode == 200;
  }

  Future<String?> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String username,
    required String githubUsername,
  }) async {
    try {
      if (await doesAccountExist(email)) {
        return 'This email is already registered. Please sign in.';
      }
      if (!await doesGithubUserExist(githubUsername)) {
        return 'GitHub username not found. Please enter a valid one.';
      }

      final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final user = credential.user;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'displayName': name,
          'username': username,
          'githubUsername': githubUsername,
          'email': email,
          'isProfileComplete': true,
          'isVerified': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> signInWithEmail({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> signInWithGoogle() async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        userCredential = await _auth.signInWithPopup(googleProvider);
      } else {
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return 'Sign in aborted.';

        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        userCredential = await _auth.signInWithCredential(credential);
      }

      final user = userCredential.user;
      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'displayName': user.displayName ?? '',
            'email': user.email ?? '',
            'photoBase64': '',
            'isProfileComplete': false,
            'isVerified': true,
          });
        }
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        return 'An account already exists with this email using a different sign-in method. Please sign in with your email and password instead.';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signInWithGithub() async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        GithubAuthProvider githubProvider = GithubAuthProvider();
        userCredential = await _auth.signInWithPopup(githubProvider);
      } else {
        return 'GitHub sign-in is currently optimized for Web. Please use Web version.';
      }

      final user = userCredential.user;
      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'displayName': user.displayName ?? '',
            'email': user.email ?? '',
            'githubUsername': user.displayName ?? '',
            'isProfileComplete': false,
            'isVerified': true,
          });
        }
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        return 'An account already exists with this email using a different sign-in method. Please sign in with your email and password instead.';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<bool> sendPasswordResetOtp(String email) async {
    final response = await http.post(
      Uri.parse('http://localhost:3000/api/send-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    return response.statusCode == 200;
  }

  Future<bool> verifyPasswordResetOtp(String email, String otp) async {
    final response = await http.post(
      Uri.parse('http://localhost:3000/api/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'otp': otp}),
    );
    return response.statusCode == 200;
  }

  Future<String?> resetPassword(String email, String newPassword) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return 'A password reset link has been sent to your email. Please check your inbox.';
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}