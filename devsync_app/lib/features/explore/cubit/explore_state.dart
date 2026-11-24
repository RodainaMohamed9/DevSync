
import 'package:equatable/equatable.dart';

import '../../projects/data/models/discovery_project.dart';

enum ExploreStatus {
  initial,
  loading,
  success,
  failure,
}

enum ExploreSourceFilter {
  all,
  devsync,
  github,
}

class ExploreState extends Equatable {
  final ExploreStatus status;
  final List<DiscoveryProject> projects;

  final String query;
  final String? difficulty;

  final ExploreSourceFilter sourceFilter;

  final bool githubUnavailable;
  final bool devSyncUnavailable;

  final String? errorMessage;

  const ExploreState({
    this.status = ExploreStatus.initial,
    this.projects = const [],
    this.query = '',
    this.difficulty,
    this.sourceFilter = ExploreSourceFilter.all,
    this.githubUnavailable = false,
    this.devSyncUnavailable = false,
    this.errorMessage,
  });

  bool get hasPartialFailure =>
      githubUnavailable || devSyncUnavailable;

  List<DiscoveryProject> get filteredProjects {
    final search = query.trim().toLowerCase();

    return projects.where((project) {
      final matchesSource =
          sourceFilter == ExploreSourceFilter.all ||
          (
            sourceFilter ==
                ExploreSourceFilter.devsync &&
            project.source == ProjectSource.devsync
          ) ||
          (
            sourceFilter ==
                ExploreSourceFilter.github &&
            project.source == ProjectSource.github
          );

      final matchesDifficulty =
          difficulty == null ||
          project.difficulty == difficulty;

      final searchableText = [
        project.title,
        project.description,
        project.ownerName,
        ...project.requiredSkills,
      ].join(' ').toLowerCase();

      return matchesSource &&
          matchesDifficulty &&
          (
            search.isEmpty ||
            searchableText.contains(search)
          );
    }).toList();
  }

  ExploreState copyWith({
    ExploreStatus? status,
    List<DiscoveryProject>? projects,
    String? query,
    String? difficulty,
    ExploreSourceFilter? sourceFilter,
    bool? githubUnavailable,
    bool? devSyncUnavailable,
    String? errorMessage,
    bool clearDifficulty = false,
    bool clearError = false,
  }) {
    return ExploreState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      query: query ?? this.query,
      difficulty: clearDifficulty
          ? null
          : difficulty ?? this.difficulty,
      sourceFilter:
          sourceFilter ?? this.sourceFilter,
      githubUnavailable:
          githubUnavailable ?? this.githubUnavailable,
      devSyncUnavailable:
          devSyncUnavailable ?? this.devSyncUnavailable,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        projects,
        query,
        difficulty,
        sourceFilter,
        githubUnavailable,
        devSyncUnavailable,
        errorMessage,
      ];
}
