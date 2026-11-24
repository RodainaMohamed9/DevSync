
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../projects/data/models/discovery_project.dart';
import '../data/models/saved_project_model.dart';
import '../data/repositories/saved_projects_repository.dart';

import 'saved_projects_state.dart';

class SavedProjectsCubit
    extends Cubit<SavedProjectsState> {
  final SavedProjectsRepository _repository;

  StreamSubscription<List<SavedProjectModel>>?
      _subscription;

  int _version = 0;

  SavedProjectsCubit({
    SavedProjectsRepository? repository,
  })  : _repository =
            repository ?? SavedProjectsRepository(),
        super(const SavedProjectsState());

  Future<void> loadSavedProjects() async {
    if (isClosed) return;

    final version = ++_version;

    emit(
      state.copyWith(
        status: SavedProjectsStatus.loading,
        clearError: true,
      ),
    );

    try {
      await _subscription?.cancel();

      if (isClosed || version != _version) return;

      _subscription =
          _repository.watchSavedProjects().listen(
        (projects) {
          if (isClosed || version != _version) return;

          emit(
            state.copyWith(
              status: SavedProjectsStatus.success,
              projects: List.unmodifiable(projects),
              clearError: true,
            ),
          );
        },
        onError: (Object error) {
          if (isClosed || version != _version) return;

          emit(
            state.copyWith(
              status: SavedProjectsStatus.failure,
              errorMessage:
                  'Unable to load saved projects.',
            ),
          );
        },
      );
    } catch (_) {
      if (isClosed || version != _version) return;

      emit(
        state.copyWith(
          status: SavedProjectsStatus.failure,
          errorMessage:
              'Unable to load saved projects.',
        ),
      );
    }
  }

  Future<bool> toggleProject(
    DiscoveryProject project,
  ) async {
    if (isClosed ||
        state.status != SavedProjectsStatus.success ||
        state.isPending(project.uniqueKey)) {
      return false;
    }

    final key = project.uniqueKey;
    final wasSaved = state.isSaved(key);

    emit(
      state.copyWith(
        pendingProjects: {
          ...state.pendingProjects,
          key,
        },
        clearError: true,
      ),
    );

    try {
      if (wasSaved) {
        await _repository.removeProject(key);
      } else {
        await _repository.saveProject(project);
      }

      return true;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            errorMessage:
                'Unable to update saved projects.',
          ),
        );
      }

      return false;
    } finally {
      if (!isClosed) {
        emit(
          state.copyWith(
            pendingProjects: {
              ...state.pendingProjects,
            }..remove(key),
          ),
        );
      }
    }
  }

  void clearError() {
    if (isClosed) return;

    emit(state.copyWith(clearError: true));
  }

  @override
  Future<void> close() async {
    _version++;
    await _subscription?.cancel();
    return super.close();
  }
}
