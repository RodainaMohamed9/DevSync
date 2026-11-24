
import 'package:equatable/equatable.dart';

import '../../data/models/project_model.dart';

enum ProjectsStatus {
  initial,
  loading,
  success,
  failure,
}

enum ProjectOperationStatus {
  idle,
  loading,
  success,
  failure,
}

class ProjectsState extends Equatable {
  final ProjectsStatus status;
  final ProjectOperationStatus operationStatus;

  final List<ProjectModel> projects;

  final String? errorMessage;
  final String? operationMessage;
  final String? createdProjectId;

  const ProjectsState({
    this.status = ProjectsStatus.initial,
    this.operationStatus = ProjectOperationStatus.idle,
    this.projects = const [],
    this.errorMessage,
    this.operationMessage,
    this.createdProjectId,
  });

  bool get isLoading =>
      status == ProjectsStatus.loading;

  bool get isOperating =>
      operationStatus == ProjectOperationStatus.loading;

  bool get isEmpty =>
      status == ProjectsStatus.success &&
      projects.isEmpty;

  ProjectsState copyWith({
    ProjectsStatus? status,
    ProjectOperationStatus? operationStatus,
    List<ProjectModel>? projects,
    String? errorMessage,
    String? operationMessage,
    String? createdProjectId,
    bool clearError = false,
    bool clearOperation = false,
  }) {
    return ProjectsState(
      status: status ?? this.status,
      operationStatus:
          operationStatus ?? this.operationStatus,
      projects: projects ?? this.projects,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
      operationMessage: clearOperation
          ? null
          : operationMessage ?? this.operationMessage,
      createdProjectId: clearOperation
          ? null
          : createdProjectId ?? this.createdProjectId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        operationStatus,
        projects,
        errorMessage,
        operationMessage,
        createdProjectId,
      ];
}
