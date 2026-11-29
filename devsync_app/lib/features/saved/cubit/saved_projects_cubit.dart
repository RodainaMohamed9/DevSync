
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../projects/data/models/discovery_project.dart';
import '../data/models/saved_project_model.dart';
import '../data/repositories/saved_projects_repository.dart';

import 'saved_projects_state.dart';

class SavedProjectsCubit extends Cubit<SavedProjectsStates> {
  final SavedProjectsRepository _repository;

  List<SavedProjectModel> projects = [];
  Set<String> pendingProjects = {};

  StreamSubscription<List<SavedProjectModel>>? subscription;

  int requestVersion = 0;

  String? errorMessage;

  SavedProjectsCubit({
    SavedProjectsRepository? repository,
  })  : _repository = repository ?? SavedProjectsRepository(),
        super(SavedProjectsInitialState());

  Future<void> loadSavedProjects() async {
    if (isClosed || state is SavedProjectsLoadingState) return;

    final version = ++requestVersion;

    emit(SavedProjectsLoadingState());

    try {
      await subscription?.cancel();

      if (isClosed || version != requestVersion) return;

      subscription = _repository.watchSavedProjects().listen(
            (savedProjects) {
          if (isClosed || version != requestVersion) return;

          projects = List.unmodifiable(savedProjects);
          errorMessage = null;

          _emitSuccess();
        },
        onError: (Object error) {
          if (isClosed || version != requestVersion) return;

          errorMessage = 'Unable to load saved projects.';

          emit(
            SavedProjectsErrorState(
              message: errorMessage!,
            ),
          );
        },
      );
    } catch (_) {
      if (isClosed || version != requestVersion) return;

      errorMessage = 'Unable to load saved projects.';

      emit(
        SavedProjectsErrorState(
          message: errorMessage!,
        ),
      );
    }
  }

  Future<bool> toggleProject(
      DiscoveryProject project,
      ) async {
    if (isClosed ||
        (state is! SavedProjectsSuccessState &&
            state is! SavedProjectsEmptyState) ||
        pendingProjects.contains(project.uniqueKey)) {
      return false;
    }

    final key = project.uniqueKey;
    final wasSaved = projects.any(
          (item) => item.project.uniqueKey == key,
    );

    pendingProjects = {
      ...pendingProjects,
      key,
    };

    errorMessage = null;

    _emitSuccess();

    try {
      if (wasSaved) {
        await _repository.removeProject(key);
      } else {
        await _repository.saveProject(project);
      }

      return true;
    } catch (_) {
      if (!isClosed) {
        errorMessage = 'Unable to update saved projects.';

        _emitSuccess();
      }

      return false;
    } finally {
      if (!isClosed) {
        pendingProjects = {
          ...pendingProjects,
        }..remove(key);

        _emitSuccess();
      }
    }
  }

  void _emitSuccess() {
    if (isClosed) return;

    if (projects.isEmpty) {
      emit(
        SavedProjectsEmptyState(
          pendingProjects: pendingProjects,
        ),
      );
    } else {
      emit(
        SavedProjectsSuccessState(
          projects: projects,
          pendingProjects: pendingProjects,
          errorMessage: errorMessage,
        ),
      );
    }
  }

  void clearError() {
    if (isClosed) return;

    errorMessage = null;

    _emitSuccess();
  }

  @override
  Future<void> close() async {
    requestVersion++;

    await subscription?.cancel();

    return super.close();
  }
}
