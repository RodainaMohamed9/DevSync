
import '../../data/models/project_model.dart';

abstract class ProjectsStates {}

class ProjectsInitialState extends ProjectsStates {}

class ProjectsLoadingState extends ProjectsStates {}

class ProjectsEmptyState extends ProjectsStates {
  final ProjectOperationStatus operationStatus;
  final String? operationMessage;
  final String? createdProjectId;

  ProjectsEmptyState({
    this.operationStatus = ProjectOperationStatus.idle,
    this.operationMessage,
    this.createdProjectId,
  });

  bool get isOperating =>
      operationStatus == ProjectOperationStatus.loading;
}

class ProjectsSuccessState extends ProjectsStates {
  final List<ProjectModel> projects;
  final ProjectOperationStatus operationStatus;
  final String? operationMessage;
  final String? createdProjectId;

  ProjectsSuccessState({
    required this.projects,
    this.operationStatus = ProjectOperationStatus.idle,
    this.operationMessage,
    this.createdProjectId,
  });

  bool get isOperating =>
      operationStatus == ProjectOperationStatus.loading;

  bool get isEmpty => projects.isEmpty;
}

class ProjectsErrorState extends ProjectsStates {
  final String errorMessage;

  ProjectsErrorState(this.errorMessage);
}

enum ProjectOperationStatus {
  idle,
  loading,
  success,
  failure,
}
