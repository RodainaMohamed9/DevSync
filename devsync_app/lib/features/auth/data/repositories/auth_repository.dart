import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devsync/core/services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  static const _timeout = Duration(seconds: 20);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  User? get currentUser => _auth.currentUser;

  // ==================================================
  // EMAIL AUTHENTICATION
  // ==================================================

  Future<String?> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String username,
    required String githubUsername,
  }) async {
    try {
      if (!await doesGithubUserExist(githubUsername)) {
        return 'Please enter a valid GitHub username.';
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        return 'Unable to create your account.';
      }

      await user.updateDisplayName(name.trim());

      await _users.doc(user.uid).set({
        'uid': user.uid,
        'displayName': name.trim(),
        'username': username.trim(),
        'githubUsername': githubUsername.trim(),
        'email': email.trim(),
        'photoBase64': '',
        'photoUrl': '',
        'isProfileComplete': true,
        'isVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (_) {
      return 'Unable to complete registration. Please try again.';
    }
  }

  Future<String?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (_) {
      return 'Unable to sign in. Please try again.';
    }
  }
  // ==================================================
  // GOOGLE AUTHENTICATION
  // ==================================================

  Future<String?> signInWithGoogle() async {
    try {
      late final UserCredential credential;

      if (kIsWeb) {
        final provider = GoogleAuthProvider();

        provider.setCustomParameters({'prompt': 'select_account'});

        credential = await _auth.signInWithPopup(provider);
      } else {
        final googleUser = await _googleSignIn.signIn();

        if (googleUser == null) {
          return 'Google sign-in was cancelled.';
        }

        final googleAuth = await googleUser.authentication;

        final firebaseCredential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        credential = await _auth.signInWithCredential(firebaseCredential);
      }

      await _syncSocialProfile(
        credential: credential,
        providerId: 'google.com',
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } on PlatformException catch (e) {
      if (e.code == 'sign_in_failed') {
        return 'Google sign-in failed. Please check the app configuration.';
      }

      return 'Unable to sign in with Google.';
    } catch (_) {
      return 'Unable to sign in with Google. Please try again.';
    }
  }

  // ==================================================
  // GITHUB AUTHENTICATION
  // ==================================================

  Future<String?> signInWithGithub() async {
    try {
      final provider = GithubAuthProvider();

      provider.addScope('read:user');
      provider.addScope('user:email');

      final UserCredential credential;

      if (kIsWeb) {
        credential = await _auth.signInWithPopup(provider);
      } else {
        credential = await _auth.signInWithProvider(provider);
      }

      await _syncSocialProfile(
        credential: credential,
        providerId: 'github.com',
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (_) {
      return 'Unable to sign in with GitHub. Please try again.';
    }
  }

  Future<String?> linkAccount(String providerId) async {
    final user = _auth.currentUser;
    if (user == null) return 'Please sign in first.';
    if (user.providerData.any((p) => p.providerId == providerId)) return null;
    try {
      if (providerId == 'github.com') {
        final provider = GithubAuthProvider()
          ..addScope('read:user')
          ..addScope('user:email');
        if (kIsWeb) {
          await user.linkWithPopup(provider);
        } else {
          await user.linkWithProvider(provider);
        }
      } else if (providerId == 'google.com') {
        if (kIsWeb) {
          final provider = GoogleAuthProvider();
          provider.setCustomParameters({'prompt': 'select_account'});
          await user.linkWithPopup(provider);
        } else {
          await _googleSignIn.signOut();
          final account = await _googleSignIn.signIn();
          if (account == null) return 'Google linking was cancelled.';
          final auth = await account.authentication;
          await user.linkWithCredential(
            GoogleAuthProvider.credential(
              accessToken: auth.accessToken,
              idToken: auth.idToken,
            ),
          );
        }
      } else {
        return 'Unsupported provider.';
      }
      await user.reload();
      final refreshed = _auth.currentUser;
      if (refreshed?.uid != user.uid ||
          !refreshed!.providerData.any((p) => p.providerId == providerId)) {
        return 'Account linking could not be confirmed. Please try again.';
      }
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'Account linking ($providerId): FirebaseAuthException ${e.code}',
      );
      return '${_mapAuthError(e)} (${e.code})';
    } on PlatformException catch (e) {
      debugPrint('Account linking ($providerId): PlatformException ${e.code}');
      return 'Unable to link account (${e.code}).';
    } catch (e) {
      debugPrint('Account linking ($providerId): ${e.runtimeType}');
      return 'Unable to link account (${e.runtimeType}).';
    }
  }

  // ==================================================
  // SOCIAL PROFILE SYNCHRONIZATION
  // ==================================================

  Future<void> _syncSocialProfile({
    required UserCredential credential,
    required String providerId,
  }) async {
    final user = credential.user;

    if (user == null) {
      throw StateError('Authenticated user not found.');
    }

    final profile = credential.additionalUserInfo?.profile;

    final displayName = _firstNonEmpty([user.displayName, profile?['name']]);

    final email = _firstNonEmpty([user.email, profile?['email']]);

    final photoUrl = _firstNonEmpty([
      user.photoURL,
      profile?['avatar_url'],
      profile?['picture'],
    ]);

    final githubUsername = providerId == 'github.com'
        ? _firstNonEmpty([
            profile?['login'],
            credential.additionalUserInfo?.username,
          ])
        : '';

    final reference = _users.doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      // Existing user: preserve all saved profile information.
      if (snapshot.exists) {
        final data = snapshot.data()!;

        final updates = <String, dynamic>{
          'lastLoginAt': FieldValue.serverTimestamp(),
          'authProviders': FieldValue.arrayUnion([providerId]),
        };

        void fillMissing(String key, String value) {
          if (_asString(data[key]).isEmpty && value.isNotEmpty) {
            updates[key] = value;
          }
        }

        fillMissing('displayName', displayName);
        fillMissing('email', email);
        fillMissing('photoUrl', photoUrl);
        fillMissing('githubUsername', githubUsername);

        final mergedData = {...data, ...updates};

        updates['isProfileComplete'] =
            data['isProfileComplete'] == true && isProfileComplete(mergedData);

        if (user.emailVerified) {
          updates['isVerified'] = true;
        }

        transaction.update(reference, updates);
        return;
      }

      // New user: save provider data without requesting it again.
      transaction.set(reference, {
        'uid': user.uid,
        'displayName': displayName,
        'username': githubUsername,
        'githubUsername': githubUsername,
        'email': email,
        'photoUrl': photoUrl,
        'photoBase64': '',
        'authProviders': [providerId],
        'isProfileComplete': false,
        'isVerified': user.emailVerified,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // ==================================================
  // PROFILE MANAGEMENT
  // ==================================================

  bool isProfileComplete(Map<String, dynamic> data) {
    return [
      'displayName',
      'username',
      'githubUsername',
      'email',
    ].every((key) => _asString(data[key]).isNotEmpty);
  }

  Future<String?> completeProfile({
    required String name,
    required String username,
    required String githubUsername,
  }) async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        return 'Please sign in again.';
      }

      if (name.trim().isEmpty ||
          username.trim().isEmpty ||
          githubUsername.trim().isEmpty) {
        return 'Please complete all required fields.';
      }

      if (!await doesGithubUserExist(githubUsername)) {
        return 'GitHub username not found.';
      }

      final reference = _users.doc(user.uid);
      final snapshot = await reference.get();

      if (!snapshot.exists) {
        return 'Your profile could not be found.';
      }

      final data = snapshot.data()!;

      final updates = <String, dynamic>{
        'displayName': name.trim(),
        'username': username.trim(),
        'githubUsername': githubUsername.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final mergedData = {...data, ...updates};

      if (!isProfileComplete(mergedData)) {
        return 'Your profile is missing required information.';
      }

      updates['isProfileComplete'] = true;

      await user.updateDisplayName(name.trim());
      await reference.update(updates);

      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (_) {
      return 'Unable to save your profile. Please try again.';
    }
  }

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final snapshot = await _users.doc(uid).get();

    return snapshot.data();
  }

  Stream<Map<String, dynamic>?> watchUserData(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) => snapshot.data());
  }

  // ==================================================
  // GITHUB USERNAME VALIDATION
  // ==================================================

  Future<bool> doesGithubUserExist(String username) async {
    final value = username.trim();

    if (value.isEmpty) {
      return false;
    }

    final response = await http
        .get(
          Uri.https('api.github.com', '/users/$value'),
          headers: {'Accept': 'application/vnd.github+json'},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      return true;
    }

    if (response.statusCode == 404) {
      return false;
    }

    throw StateError('GitHub validation unavailable.');
  }

  // ==================================================
  // EMAIL VERIFICATION
  // ==================================================

  Future<String?> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        return 'Please sign in again.';
      }

      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }

      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    }
  }

  Future<bool> refreshEmailVerification() async {
    await _auth.currentUser?.reload();

    final user = _auth.currentUser;

    if (user == null || !user.emailVerified) {
      return false;
    }

    await user.getIdToken(true);

    await _users.doc(user.uid).update({'isVerified': true});

    return true;
  }
  // ==================================================
  // PASSWORD RESET
  // ==================================================

  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());

      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return null;
      }

      return _mapAuthError(e);
    } catch (_) {
      return 'Unable to send password reset email.';
    }
  }
  // ==================================================
  // SIGN OUT
  // ==================================================

  Future<void> signOut() async {
    try {
      await NotificationService.instance.unregisterDevice();
    } catch (_) {
      debugPrint('Notification cleanup failed.');
    }

    try {
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }
    } finally {
      await _auth.signOut();
    }
  }
  // ==================================================
  // HELPERS
  // ==================================================

  String _asString(dynamic value) {
    return value is String ? value.trim() : '';
  }

  String _firstNonEmpty(List<dynamic> values) {
    for (final value in values) {
      final text = _asString(value);

      if (text.isNotEmpty) {
        return text;
      }
    }

    return '';
  }

  String _mapAuthError(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'email-already-in-use':
        return 'This email is already registered. Please sign in.';

      case 'weak-password':
        return 'Please choose a stronger password.';

      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Invalid email or password.';

      case 'user-disabled':
        return 'This account has been disabled.';

      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';

      case 'network-request-failed':
        return 'Please check your internet connection.';

      case 'account-exists-with-different-credential':
        return 'This email is linked to another sign-in method. '
            'Sign in using your original method, then open Profile > Linked Accounts to connect this provider.';

      case 'credential-already-in-use':
        return 'This credential is linked to another account.';

      case 'operation-not-allowed':
        return 'This sign-in method is currently unavailable.';

      case 'popup-closed-by-user':
      case 'web-context-canceled':
      case 'cancelled-popup-request':
        return 'Sign-in was cancelled.';

      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
