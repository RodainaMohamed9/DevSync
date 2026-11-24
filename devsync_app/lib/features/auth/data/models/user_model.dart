class UserModel {
  final String uid;
  final String name;
  final String username;
  final String email;
  final String githubUsername;
  final String photoUrl;
  final String photoBase64;
  final bool isProfileComplete;
  final bool isVerified;
  final List<String> authProviders;

  const UserModel({
    required this.uid,
    required this.name,
    required this.username,
    required this.email,
    required this.githubUsername,
    required this.photoUrl,
    required this.isProfileComplete,
    this.photoBase64 = '',
    this.isVerified = false,
    this.authProviders = const [],
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    String readString(String key) {
      final value = map[key];
      return value is String ? value : '';
    }

    return UserModel(
      uid: readString('uid'),
      name: readString('displayName'),
      username: readString('username'),
      email: readString('email'),
      githubUsername: readString('githubUsername'),
      photoUrl: readString('photoUrl'),
      photoBase64: readString('photoBase64'),
      isProfileComplete: map['isProfileComplete'] == true,
      isVerified: map['isVerified'] == true,
      authProviders: map['authProviders'] is List
          ? List<String>.from(
              (map['authProviders'] as List).whereType<String>(),
            )
          : const [],
    );
  }

  bool get hasMissingInformation =>
      name.trim().isEmpty ||
      username.trim().isEmpty ||
      githubUsername.trim().isEmpty ||
      email.trim().isEmpty;

  bool get needsProfileCompletion =>
      !isProfileComplete || hasMissingInformation;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': name,
      'username': username,
      'email': email,
      'githubUsername': githubUsername,
      'photoUrl': photoUrl,
      'photoBase64': photoBase64,
      'isProfileComplete': isProfileComplete,
      'isVerified': isVerified,
      'authProviders': authProviders,
    };
  }
}
