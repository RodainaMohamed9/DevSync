import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/project_model.dart';
import '../../data/repositories/project_repository.dart';
import 'projects_state.dart';
import '../../../../core/network/api_client.dart';

enum ProjectsMode { explore, myProjects }

class ProjectsCubit extends Cubit<ProjectsStates> {
  final ProjectRepository repository;

  StreamSubscription<List<ProjectModel>>? subscription;

  ProjectsMode mode = ProjectsMode.explore;

  List<ProjectModel> projects = [];

  ProjectOperationStatus operationStatus = ProjectOperationStatus.idle;

  String? operationMessage;
  String? createdProjectId;

  int requestVersion = 0;

  ProjectsCubit({ProjectRepository? repository})
    : repository = repository ?? ProjectRepository(),
      super(ProjectsInitialState());

  Future<void> loadOpenProjects() {
    return _subscribe(ProjectsMode.explore);
  }

  Future<void> loadMyProjects() {
    return _subscribe(ProjectsMode.myProjects);
  }

  Future<void> _subscribe(ProjectsMode newMode) async {
    if (isClosed) return;

    int version = ++requestVersion;

    mode = newMode;

    emit(ProjectsLoadingState());

    await subscription?.cancel();

    if (isClosed || version != requestVersion) return;

    projects = [];

    operationStatus = ProjectOperationStatus.idle;
    operationMessage = null;
    createdProjectId = null;

    try {
      final stream = mode == ProjectsMode.explore
          ? repository.watchOpenProjects()
          : repository.watchMyProjects();

      subscription = stream.listen(
        (newProjects) {
          if (!_isActive(version)) return;

          projects = newProjects;

          _emitSuccess();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!_isActive(version)) return;

          _handleLoadError(error, stackTrace);
        },
      );
    } catch (error, stackTrace) {
      if (!_isActive(version)) return;

      _handleLoadError(error, stackTrace);
    }
  }

  bool _isActive(int version) {
    return !isClosed && requestVersion == version;
  }

  void _emitSuccess() {
    if (isClosed) return;

    if (projects.isEmpty) {
      emit(
        ProjectsEmptyState(
          operationStatus: operationStatus,
          operationMessage: operationMessage,
          createdProjectId: createdProjectId,
        ),
      );
      return;
    }

    emit(
      ProjectsSuccessState(
        projects: List.unmodifiable(projects),
        operationStatus: operationStatus,
        operationMessage: operationMessage,
        createdProjectId: createdProjectId,
      ),
    );
  }

  Future<void> retry() {
    return _subscribe(mode);
  }

  Future<String?> createProject({
    required String title,
    required String description,
    required List<String> requiredSkills,
    required String difficulty,
    required String repositoryUrl,
    String contributionType = 'General',
    List<Map<String, dynamic>> initialTasks = const [],
    String? draftProjectId,
  }) async {
    if (isClosed || _isOperating) return null;

    _startOperation();

    try {
      final projectId = await repository.createProject(
        title: title,
        description: description,
        requiredSkills: requiredSkills,
        difficulty: difficulty,
        repositoryUrl: repositoryUrl,
        contributionType: contributionType,
        initialTasks: initialTasks,
        draftProjectId: draftProjectId,
      );

      if (isClosed) return null;

      operationStatus = ProjectOperationStatus.success;
      operationMessage = 'Project created successfully.';
      createdProjectId = projectId;

      _emitSuccess();

      return projectId;
    } catch (error, stackTrace) {
      if (!isClosed) {
        _handleOperationError(error, stackTrace);
      }

      return null;
    }
  }

  Future<bool> updateProject({
    required String projectId,
    required String title,
    required String description,
    required List<String> requiredSkills,
    required String difficulty,
    required String repositoryUrl,
    String contributionType = 'General',
  }) {
    return _executeOperation(
      action: () => repository.updateProject(
        projectId: projectId,
        title: title,
        description: description,
        requiredSkills: requiredSkills,
        difficulty: difficulty,
        repositoryUrl: repositoryUrl,
        contributionType: contributionType,
      ),
      successMessage: 'Project updated successfully.',
    );
  }

  Future<bool> deleteProject(String projectId) {
    return _executeOperation(
      action: () => repository.deleteProject(projectId),
      successMessage: 'Project permanently deleted.',
    );
  }

  Future<bool> closeProject(String projectId) {
    return _executeOperation(
      action: () => repository.updateProjectStatus(projectId, 'closed'),
      successMessage: 'Project closed successfully.',
    );
  }

  Future<bool> reopenProject(String projectId) {
    return _executeOperation(
      action: () => repository.updateProjectStatus(projectId, 'open'),
      successMessage: 'Project reopened successfully.',
    );
  }

  bool get _isOperating => operationStatus == ProjectOperationStatus.loading;

  void _startOperation() {
    operationStatus = ProjectOperationStatus.loading;
    operationMessage = null;
    createdProjectId = null;

    _emitSuccess();
  }

  Future<bool> _executeOperation({
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    if (isClosed || _isOperating) return false;

    _startOperation();

    try {
      await action();

      if (isClosed) return false;

      operationStatus = ProjectOperationStatus.success;
      operationMessage = successMessage;

      _emitSuccess();

      return true;
    } catch (error, stackTrace) {
      if (!isClosed) {
        _handleOperationError(error, stackTrace);
      }

      return false;
    }
  }

  void resetOperation() {
    if (isClosed || _isOperating) return;

    operationStatus = ProjectOperationStatus.idle;
    operationMessage = null;
    createdProjectId = null;

    _emitSuccess();
  }

  void _handleLoadError(Object error, StackTrace stackTrace) {
    developer.log(
      'Failed to load projects.',
      name: 'ProjectsCubit',
      error: error,
      stackTrace: stackTrace,
    );

    emit(ProjectsErrorState(_mapError(error)));
  }

  void _handleOperationError(Object error, StackTrace stackTrace) {
    developer.log(
      'Project operation failed.',
      name: 'ProjectsCubit',
      error: error,
      stackTrace: stackTrace,
    );

    operationStatus = ProjectOperationStatus.failure;
    operationMessage = _mapError(error);
    createdProjectId = null;

    _emitSuccess();
  }

  String _mapError(Object error) {
    if (error is ApiException) return error.message;
    if (error is ArgumentError) {
      return error.message?.toString() ?? 'Invalid project information.';
    }

    if (error is StateError) {
      return error.message;
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission '
              'to perform this action.';

        case 'unauthenticated':
          return 'Please sign in again.';

        case 'unavailable':
        case 'deadline-exceeded':
          return 'Connection unavailable. '
              'Please try again.';

        case 'not-found':
          return 'Project not found.';

        case 'failed-precondition':
          return 'Projects are temporarily unavailable.';

        case 'resource-exhausted':
          return 'Service limit reached. '
              'Please try again later.';
      }
    }

    return 'Something went wrong. Please try again.';
  }

  @override
  Future<void> close() async {
    requestVersion++;

    await subscription?.cancel();

    return super.close();
  }
}
