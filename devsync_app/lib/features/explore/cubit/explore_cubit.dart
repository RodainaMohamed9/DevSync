
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../projects/data/repositories/discovery_repository.dart';

import 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  final DiscoveryRepository _repository;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  ExploreCubit({
    DiscoveryRepository? repository,
  })  : _repository =
            repository ?? DiscoveryRepository(),
        super(const ExploreState());

  Future<void> loadProjects() async {
    if (isClosed ||
        state.status == ExploreStatus.loading) {
      return;
    }

    emit(
      state.copyWith(
        status: ExploreStatus.loading,
        clearError: true,
      ),
    );

    try {
      final user = _auth.currentUser;

      if (user == null || !user.emailVerified) {
        throw StateError(
          'Verified account required.',
        );
      }

      final uid = user.uid;

      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      final data = snapshot.data();

      if (data == null) {
        throw StateError(
          'Developer profile not found.',
        );
      }

      final rawSkills = data['skills'];

      final skills = rawSkills is List
          ? rawSkills.whereType<String>().toList()
          : <String>[];

      final result =
          await _repository.discoverProjects(
        skills: skills,
      );

      if (isClosed) return;

      if (_auth.currentUser?.uid != uid) {
        throw StateError(
          'Authentication session changed.',
        );
      }

      if (result.allSourcesUnavailable) {
        emit(
          state.copyWith(
            status: ExploreStatus.failure,
            githubUnavailable: true,
            devSyncUnavailable: true,
            errorMessage:
                'Project sources are unavailable.',
          ),
        );

        return;
      }

      emit(
        state.copyWith(
          status: ExploreStatus.success,
          projects: result.projects,
          githubUnavailable:
              result.githubUnavailable,
          devSyncUnavailable:
              result.devSyncUnavailable,
          clearError: true,
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Explore loading failed.',
        name: 'ExploreCubit',
        error: error,
        stackTrace: stackTrace,
      );

      if (isClosed) return;

      emit(
        state.copyWith(
          status: ExploreStatus.failure,
          errorMessage:
              'Unable to load projects. '
              'Please try again.',
        ),
      );
    }
  }

  void search(String query) {
    if (isClosed) return;

    emit(state.copyWith(query: query));
  }

  void filterBySource(
    ExploreSourceFilter source,
  ) {
    if (isClosed) return;

    emit(
      state.copyWith(
        sourceFilter: source,
      ),
    );
  }

  void filterByDifficulty(String? difficulty) {
    if (isClosed) return;

    emit(
      state.copyWith(
        difficulty: difficulty,
        clearDifficulty: difficulty == null,
      ),
    );
  }

  void clearFilters() {
    if (isClosed) return;

    emit(
      state.copyWith(
        query: '',
        sourceFilter: ExploreSourceFilter.all,
        clearDifficulty: true,
      ),
    );
  }

  Future<void> refresh() {
    return loadProjects();
  }
}
