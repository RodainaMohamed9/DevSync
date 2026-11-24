
import '../../../../core/network/api_client.dart';

import '../models/github_project_model.dart';

class GithubProjectRepository {
  final ApiClient _client;

  GithubProjectRepository({
    ApiClient? client,
  }) : _client = client ?? ApiClient();

  Future<List<GithubProjectModel>> discoverProjects({
    required List<String> skills,
    int limit = 20,
  }) async {
    final normalizedSkills = skills
        .map((skill) => skill.trim().toLowerCase())
        .where(
          (skill) =>
              skill.isNotEmpty &&
              skill.length <= 50,
        )
        .toSet()
        .take(20)
        .toList();

    final response = await _client.post(
      '/api/github/discover',
      body: {
        'skills': normalizedSkills,
        'limit': limit.clamp(1, 30).toInt(),
      },
    );

    final rawProjects = response['projects'];

    if (rawProjects is! List) {
      throw const FormatException(
        'Invalid GitHub projects response.',
      );
    }

    final projects = <GithubProjectModel>[];
    final seenIds = <String>{};

    for (final item in rawProjects) {
      if (item is! Map<String, dynamic>) {
        continue;
      }

      final project = GithubProjectModel.fromJson(item);

      if (!project.isValid ||
          !seenIds.add(project.projectId)) {
        continue;
      }

      projects.add(project);
    }

    if (rawProjects.isNotEmpty && projects.isEmpty) {
      throw const FormatException(
        'No valid GitHub projects received.',
      );
    }

    return List.unmodifiable(projects);
  }
}
