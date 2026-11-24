
class GithubProjectModel {
  final String projectId;
  final String title;
  final String fullName;
  final String description;
  final String ownerName;
  final String ownerAvatarUrl;
  final String repositoryUrl;
  final String issuesUrl;
  final String language;
  final String? license;

  final List<String> requiredSkills;

  final int stars;
  final int forks;
  final int openIssues;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const GithubProjectModel({
    required this.projectId,
    required this.title,
    required this.fullName,
    required this.description,
    required this.ownerName,
    required this.ownerAvatarUrl,
    required this.repositoryUrl,
    required this.issuesUrl,
    required this.language,
    required this.requiredSkills,
    required this.stars,
    required this.forks,
    required this.openIssues,
    this.license,
    this.createdAt,
    this.updatedAt,
  });

  static String _string(dynamic value) {
    return value is String ? value : '';
  }

  static int _number(dynamic value) {
    return value is num && value.isFinite && value >= 0
        ? value.toInt()
        : 0;
  }

  static DateTime? _date(dynamic value) {
    return value is String
        ? DateTime.tryParse(value)
        : null;
  }

  factory GithubProjectModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final skills = json['requiredSkills'];

    return GithubProjectModel(
      projectId: _string(json['projectId']),
      title: _string(json['title']),
      fullName: _string(json['fullName']),
      description: _string(json['description']),
      ownerName: _string(json['ownerName']),
      ownerAvatarUrl: _string(json['ownerAvatarUrl']),
      repositoryUrl: _string(json['repositoryUrl']),
      issuesUrl: _string(json['issuesUrl']),
      language: _string(json['language']),
      requiredSkills: skills is List
          ? List.unmodifiable(
              skills.whereType<String>(),
            )
          : const [],
      stars: _number(json['stars']),
      forks: _number(json['forks']),
      openIssues: _number(json['openIssues']),
      license: json['license'] is String
          ? json['license'] as String
          : null,
      createdAt: _date(json['createdAt']),
      updatedAt: _date(json['updatedAt']),
    );
  }

  bool get isValid {
    final uri = Uri.tryParse(repositoryUrl);

    return RegExp(r'^github_[0-9]+$')
            .hasMatch(projectId) &&
        title.trim().isNotEmpty &&
        uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'github.com' &&
        uri.userInfo.isEmpty &&
        !uri.hasPort &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        uri.pathSegments.length == 2;
  }
}
