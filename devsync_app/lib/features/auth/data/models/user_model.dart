class UserModel {
  final String uid;
  final String name;
  final String username;
  final String email;
  final String githubUsername;
  final String photoUrl;
  final bool isProfileComplete;

  UserModel({
    required this.uid,
    required this.name,
    required this.username,
    required this.email,
    required this.githubUsername,
    required this.photoUrl,
    required this.isProfileComplete,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['displayName'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      githubUsername: map['githubUsername'] ?? '',
      photoUrl: map['photoBase64'] ?? '',
      isProfileComplete: map['isProfileComplete'] ?? false,
    );
  }
}