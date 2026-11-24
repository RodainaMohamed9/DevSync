
import 'package:equatable/equatable.dart';

import '../data/models/saved_project_model.dart';

enum SavedProjectsStatus {
  initial,
  loading,
  success,
  failure,
}

class SavedProjectsState extends Equatable {
  final SavedProjectsStatus status;
  final List<SavedProjectModel> projects;
  final Set<String> pendingProjects;
  final String? errorMessage;

  const SavedProjectsState({
    this.status = SavedProjectsStatus.initial,
    this.projects = const [],
    this.pendingProjects = const {},
    this.errorMessage,
  });

  bool isSaved(String uniqueKey) {
    return projects.any(
      (item) => item.project.uniqueKey == uniqueKey,
    );
  }

  bool isPending(String uniqueKey) {
    return pendingProjects.contains(uniqueKey);
  }

  SavedProjectsState copyWith({
    SavedProjectsStatus? status,
    List<SavedProjectModel>? projects,
    Set<String>? pendingProjects,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SavedProjectsState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      pendingProjects:
          pendingProjects ?? this.pendingProjects,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        projects,
        pendingProjects,
        errorMessage,
      ];
}
