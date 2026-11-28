
import '../../projects/data/models/discovery_project.dart';

abstract class ExploreStates {}

class ExploreInitialState extends ExploreStates {}

class ExploreLoadingState extends ExploreStates {}

enum ExploreSourceFilter {
  all,
  devsync,
  github,
}

class ExploreSuccessState extends ExploreStates {
  final List<DiscoveryProject> projects;
  final String query;
  final String? difficulty;
  final ExploreSourceFilter sourceFilter;
  final bool githubUnavailable;
  final bool devSyncUnavailable;

  ExploreSuccessState({
    required this.projects,
    required this.query,
    required this.difficulty,
    required this.sourceFilter,
    required this.githubUnavailable,
    required this.devSyncUnavailable,
  });

  bool get hasPartialFailure =>
      githubUnavailable || devSyncUnavailable;

  List<DiscoveryProject> get filteredProjects {
    final search = query.trim().toLowerCase();

    return projects.where((project) {
      final matchesSource =
          sourceFilter == ExploreSourceFilter.all ||
              (sourceFilter == ExploreSourceFilter.devsync &&
                  project.source == ProjectSource.devsync) ||
              (sourceFilter == ExploreSourceFilter.github &&
                  project.source == ProjectSource.github);

      final matchesDifficulty =
          difficulty == null || project.difficulty == difficulty;

      final searchableText = [
        project.title,
        project.description,
        project.ownerName,
        ...project.requiredSkills,
      ].join(' ').toLowerCase();

      return matchesSource &&
          matchesDifficulty &&
          (search.isEmpty || searchableText.contains(search));
    }).toList();
  }
}

class ExploreErrorState extends ExploreStates {
  final String errorMessage;

  ExploreErrorState(this.errorMessage);
}
