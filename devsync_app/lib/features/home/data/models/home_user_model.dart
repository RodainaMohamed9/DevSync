
import 'dart:convert';
import 'dart:typed_data';

class HomeUserModel {
  final String displayName;
  final String photoUrl;
  final String photoBase64;
  final String bio;
  final String githubUsername;
  final Uint8List? photoBytes;
  final List<String> skills;

  HomeUserModel({
    required this.displayName,
    required this.photoUrl,
    required this.photoBase64,
    required this.bio,
    required this.githubUsername,
    required this.photoBytes,
    required this.skills,
  });

  Map<String, dynamic> toJson() {
    return {
      'displayName': displayName,
      'photoUrl': photoUrl,
      'photoBase64': photoBase64,
      'bio': bio,
      'githubUsername': githubUsername,
      'skills': skills,
    };
  }

  factory HomeUserModel.fromMap(Map<String, dynamic> map) {
    String getString(String key) => map[key]?.toString() ?? '';

    final photoBase64 = getString('photoBase64');

    Uint8List? photoBytes;

    if (photoBase64.isNotEmpty) {
      try {
        photoBytes = base64Decode(photoBase64);
      } catch (_) {
        photoBytes = null;
      }
    }

    final rawSkills = map['skills'];

    final skills = rawSkills is List
        ? rawSkills.whereType<String>().toList()
        : <String>[];

    return HomeUserModel(
      displayName: getString('displayName'),
      photoUrl: getString('photoUrl'),
      photoBase64: photoBase64,
      bio: getString('bio'),
      githubUsername: getString('githubUsername'),
      photoBytes: photoBytes,
      skills: List.unmodifiable(skills),
    );
  }

  int get profileCompletionPercent {
    var percent = 0;

    if (displayName.trim().isNotEmpty) percent += 20;

    if (photoBase64.isNotEmpty || photoUrl.trim().isNotEmpty) {
      percent += 20;
    }

    if (bio.trim().isNotEmpty) percent += 20;

    if (skills.isNotEmpty) percent += 20;

    if (githubUsername.trim().isNotEmpty) percent += 20;

    return percent;
  }
}
