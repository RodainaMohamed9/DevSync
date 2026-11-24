
import 'github_project_model.dart';
import 'project_model.dart';

enum ProjectSource {
  devsync,
  github,
}

class DiscoveryProject {
  final String projectId;
  final ProjectSource source;

  final String? ownerId;
  final String ownerName;
  final String? ownerAvatarUrl;

  final String title;
  final String description;
  final List<String> requiredSkills;

  final String difficulty;
  final String contributionType;

  final String repositoryUrl;
  final String? issuesUrl;

  final String status;

  final int? stars;
  final int? forks;
  final int? openIssues;

  final String? license;

  final DateTime? updatedAt;

  const DiscoveryProject({
    required this.projectId,
    required this.source,
    required this.ownerName,
    required this.title,
    required this.description,
    required this.requiredSkills,
    required this.difficulty,
    required this.contributionType,
    required this.repositoryUrl,
    required this.status,
    this.ownerId,
    this.ownerAvatarUrl,
    this.issuesUrl,
    this.stars,
    this.forks,
    this.openIssues,
    this.license,
    this.updatedAt,
  });

  bool get isExternal =>
      source == ProjectSource.github;

  bool get canSendRequest =>
      source == ProjectSource.devsync &&
      status == 'open' &&
      ownerId != null &&
      ownerId!.isNotEmpty;

  bool get hasRepository =>
      repositoryUrl.isNotEmpty;

  String get uniqueKey =>
      '${source.name}:$projectId';

  factory DiscoveryProject.fromDevSync(
    ProjectModel project,
  ) {
    return DiscoveryProject(
      projectId: project.projectId,
      source: ProjectSource.devsync,
      ownerId: project.ownerId,
      ownerName: project.ownerName,
      title: project.title,
      description: project.description,
      requiredSkills: List.unmodifiable(
        project.requiredSkills,
      ),
      difficulty: project.difficulty,
      contributionType: project.contributionType,
      repositoryUrl: project.repositoryUrl,
      status: project.status,
      updatedAt:
          project.updatedAt ?? project.createdAt,
    );
  }

  factory DiscoveryProject.fromGithub(
    GithubProjectModel project,
  ) {
    return DiscoveryProject(
      projectId: project.projectId,
      source: ProjectSource.github,
      ownerName: project.ownerName,
      ownerAvatarUrl: project.ownerAvatarUrl,
      title: project.title,
      description: project.description,
      requiredSkills: project.requiredSkills,
      difficulty: 'Unknown',
      contributionType: 'General',
      repositoryUrl: project.repositoryUrl,
      issuesUrl: project.issuesUrl,
      status: 'external',
      stars: project.stars,
      forks: project.forks,
      openIssues: project.openIssues,
      license: project.license,
      updatedAt: project.updatedAt,
    );
  }

  Map<String, dynamic> toAIMap() {
    return {
      'projectId': uniqueKey,
      'source': source.name,
      'title': title,
      'description': description,
      'requiredSkills': requiredSkills,
      'difficulty': difficulty,
      'contributionType': contributionType,
    };
  }

  Map<String, dynamic> toCardMap() {
    return {
      'projectId': projectId,
      'uniqueKey': uniqueKey,
      'source': source.name,
      'ownerId': ownerId,
      'owner': ownerName,
      'ownerAvatarUrl': ownerAvatarUrl,
      'title': title,
      'description': description,
      'skills': requiredSkills,
      'difficulty': difficulty,
      'contributionType': contributionType,
      'repositoryUrl': repositoryUrl,
      'issuesUrl': issuesUrl,
      'status': status,
      'stars': stars,
      'forks': forks,
      'openIssues': openIssues,
      'license': license,
      'external': isExternal,
      'canSendRequest': canSendRequest,
    };
  }
}
