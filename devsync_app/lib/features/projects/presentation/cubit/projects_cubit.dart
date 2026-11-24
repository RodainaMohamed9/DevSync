
import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/project_model.dart';
import '../../data/repositories/project_repository.dart';
import 'projects_state.dart';

enum ProjectsMode {
  explore,
  myProjects,
}

class ProjectsCubit extends Cubit<ProjectsState> {
  final ProjectRepository _repository;

  StreamSubscription<List<ProjectModel>>? _subscription;

  ProjectsMode _mode = ProjectsMode.explore;

  int _subscriptionVersion = 0;

  ProjectsCubit({
    ProjectRepository? repository,
  })  : _repository = repository ?? ProjectRepository(),
        super(const ProjectsState());

  // ========================================
  // SAFE STATE EMISSION
  // ========================================

  void _emitSafely(ProjectsState newState) {
    if (!isClosed) {
      emit(newState);
    }
  }

  // ========================================
  // LOAD EXPLORE PROJECTS
  // ========================================

  Future<void> loadOpenProjects() {
    return _subscribe(ProjectsMode.explore);
  }

  // ========================================
  // LOAD MY PROJECTS
  // ========================================

  Future<void> loadMyProjects() {
    return _subscribe(ProjectsMode.myProjects);
  }

  // ========================================
  // FIRESTORE SUBSCRIPTION
  // ========================================

  Future<void> _subscribe(ProjectsMode mode) async {
    if (isClosed) return;

    final version = ++_subscriptionVersion;

    _mode = mode;

    _emitSafely(
      state.copyWith(
        status: ProjectsStatus.loading,
        projects: const [],
        clearError: true,
      ),
    );

    try {
      await _subscription?.cancel();

      if (isClosed ||
          version != _subscriptionVersion) {
        return;
      }

      final stream = mode == ProjectsMode.explore
          ? _repository.watchOpenProjects()
          : _repository.watchMyProjects();

      _subscription = stream.listen(
        (projects) {
          if (isClosed ||
              version != _subscriptionVersion) {
            return;
          }

          _emitSafely(
            state.copyWith(
              status: ProjectsStatus.success,
              projects: List.unmodifiable(projects),
              clearError: true,
            ),
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          if (isClosed ||
              version != _subscriptionVersion) {
            return;
          }

          _handleLoadError(error, stackTrace);
        },
      );
    } catch (error, stackTrace) {
      if (isClosed ||
          version != _subscriptionVersion) {
        return;
      }

      _handleLoadError(error, stackTrace);
    }
  }

  // ========================================
  // RETRY
  // ========================================

  Future<void> retry() {
    return _subscribe(_mode);
  }

  // ========================================
  // CREATE PROJECT
  // ========================================

  Future<String?> createProject({
    required String title,
    required String description,
    required List<String> requiredSkills,
    required String difficulty,
    required String repositoryUrl,
    String contributionType = 'General',
  }) async {
    if (isClosed || state.isOperating) {
      return null;
    }

    _startOperation();

    try {
      final projectId = await _repository.createProject(
        title: title,
        description: description,
        requiredSkills: requiredSkills,
        difficulty: difficulty,
        repositoryUrl: repositoryUrl,
        contributionType: contributionType,
      );

      _emitSafely(
        state.copyWith(
          operationStatus:
              ProjectOperationStatus.success,
          operationMessage:
              'Project created successfully.',
          createdProjectId: projectId,
        ),
      );

      return projectId;
    } catch (error, stackTrace) {
      _handleOperationError(error, stackTrace);

      return null;
    }
  }

  // ========================================
  // UPDATE PROJECT
  // ========================================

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
      action: () => _repository.updateProject(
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

  // ========================================
  // CLOSE PROJECT
  // ========================================

  Future<bool> closeProject(String projectId) {
    return _executeOperation(
      action: () => _repository.updateProjectStatus(
        projectId,
        'closed',
      ),
      successMessage: 'Project closed successfully.',
    );
  }

  // ========================================
  // REOPEN PROJECT
  // ========================================

  Future<bool> reopenProject(String projectId) {
    return _executeOperation(
      action: () => _repository.updateProjectStatus(
        projectId,
        'open',
      ),
      successMessage: 'Project reopened successfully.',
    );
  }

  // ========================================
  // COMMON OPERATION HANDLER
  // ========================================

  void _startOperation() {
    _emitSafely(
      state.copyWith(
        operationStatus:
            ProjectOperationStatus.loading,
        clearOperation: true,
      ),
    );
  }

  Future<bool> _executeOperation({
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    if (isClosed || state.isOperating) {
      return false;
    }

    _startOperation();

    try {
      await action();

      _emitSafely(
        state.copyWith(
          operationStatus:
              ProjectOperationStatus.success,
          operationMessage: successMessage,
        ),
      );

      return true;
    } catch (error, stackTrace) {
      _handleOperationError(error, stackTrace);

      return false;
    }
  }

  // ========================================
  // RESET OPERATION
  // ========================================

  void resetOperation() {
    if (isClosed || state.isOperating) return;

    _emitSafely(
      state.copyWith(
        operationStatus:
            ProjectOperationStatus.idle,
        clearOperation: true,
      ),
    );
  }

  // ========================================
  // ERROR HANDLING
  // ========================================

  void _handleLoadError(
    Object error,
    StackTrace stackTrace,
  ) {
    developer.log(
      'Failed to load projects.',
      name: 'ProjectsCubit',
      error: error,
      stackTrace: stackTrace,
    );

    _emitSafely(
      state.copyWith(
        status: ProjectsStatus.failure,
        errorMessage: _mapError(error),
      ),
    );
  }

  void _handleOperationError(
    Object error,
    StackTrace stackTrace,
  ) {
    developer.log(
      'Project operation failed.',
      name: 'ProjectsCubit',
      error: error,
      stackTrace: stackTrace,
    );

    _emitSafely(
      state.copyWith(
        operationStatus:
            ProjectOperationStatus.failure,
        operationMessage: _mapError(error),
      ),
    );
  }

  String _mapError(Object error) {
    if (error is ArgumentError) {
      return error.message?.toString() ??
          'Invalid project information.';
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

  // ========================================
  // CLEANUP
  // ========================================

  @override
  Future<void> close() async {
    ++_subscriptionVersion;

    await _subscription?.cancel();

    return super.close();
  }
}
