class PublicDeveloperModel {
  final String uid;
  final String displayName;
  final String username;
  final String githubUsername;
  final String photoUrl;
  final String bio;
  final String level;
  final List<String> skills;

  const PublicDeveloperModel({
    required this.uid,
    required this.displayName,
    required this.username,
    required this.githubUsername,
    required this.photoUrl,
    required this.bio,
    required this.level,
    required this.skills,
  });

  static String displayLevel(String value) {
    switch (value.trim().toLowerCase()) {
      case 'intermediate':
      case 'mid-level':
      case 'mid level':
      case 'midlevel':
        return 'Mid-level';
      case 'advanced':
      case 'senior':
        return 'Senior';
      case 'beginner':
        return 'Beginner';
      default:
        return 'Unknown';
    }
  }

  factory PublicDeveloperModel.fromMap(String uid, Map<String, dynamic> data) {
    final rawSkills = data['skills'];

    return PublicDeveloperModel(
      uid: uid,
      displayName: data['displayName']?.toString() ?? '',
      username: data['username']?.toString() ?? '',
      githubUsername: data['githubUsername']?.toString() ?? '',
      photoUrl: data['photoUrl']?.toString() ?? '',
      bio: data['bio']?.toString() ?? '',
      level: displayLevel(data['level']?.toString() ?? ''),
      skills: rawSkills is List ? rawSkills.whereType<String>().toList() : [],
    );
  }
}
