import 'package:devsync/features/auth/data/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final complete = <String, dynamic>{
    'uid': 'test',
    'displayName': 'Developer',
    'username': 'dev',
    'email': 'dev@example.test',
    'githubUsername': 'dev',
    'isProfileComplete': true,
    'isVerified': true,
    'authProviders': ['password', 'github.com'],
  };
  test('complete profile does not require completion', () {
    final user = UserModel.fromMap(complete);
    expect(user.needsProfileCompletion, isFalse);
    expect(user.isVerified, isTrue);
    expect(user.toMap()['authProviders'], ['password', 'github.com']);
  });
  test('missing required fields override completion flag', () {
    final user = UserModel.fromMap({...complete, 'githubUsername': ' '});
    expect(user.needsProfileCompletion, isTrue);
  });
  test(
    'malformed profile flags and provider values do not grant verification',
    () {
      final user = UserModel.fromMap({
        'isVerified': 'true',
        'isProfileComplete': 1,
        'authProviders': ['password', 7],
      });
      expect(user.isVerified, isFalse);
      expect(user.needsProfileCompletion, isTrue);
      expect(user.authProviders, ['password']);
    },
  );
}
