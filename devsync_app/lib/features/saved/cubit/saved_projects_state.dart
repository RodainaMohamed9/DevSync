
import '../data/models/saved_project_model.dart';

abstract class SavedProjectsStates {
  bool isSaved(String uniqueKey) {
    return false;
  }

  bool isPending(String uniqueKey) {
    return false;
  }
}

class SavedProjectsInitialState extends SavedProjectsStates {}

class SavedProjectsLoadingState extends SavedProjectsStates {}

class SavedProjectsEmptyState extends SavedProjectsStates {
  final Set<String> pendingProjects;

  SavedProjectsEmptyState({
    this.pendingProjects = const {},
  });

  @override
  bool isPending(String uniqueKey) {
    return pendingProjects.contains(uniqueKey);
  }
}

class SavedProjectsSuccessState extends SavedProjectsStates {
  final List<SavedProjectModel> projects;
  final Set<String> pendingProjects;
  final String? errorMessage;

  SavedProjectsSuccessState({
    required this.projects,
    this.pendingProjects = const {},
    this.errorMessage,
  });

  @override
  bool isSaved(String uniqueKey) {
    return projects.any(
          (item) => item.project.uniqueKey == uniqueKey,
    );
  }

  @override
  bool isPending(String uniqueKey) {
    return pendingProjects.contains(uniqueKey);
  }
}

class SavedProjectsErrorState extends SavedProjectsStates {
  final String message;

  SavedProjectsErrorState({
    required this.message,
  });
}
