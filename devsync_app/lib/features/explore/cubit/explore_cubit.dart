import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../projects/data/models/discovery_project.dart';
import '../../projects/data/models/project_model.dart';
import '../../projects/data/repositories/discovery_repository.dart';
import '../../projects/data/repositories/project_repository.dart';
import 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreStates> {
  DiscoveryRepository repository = DiscoveryRepository.instance;

  FirebaseAuth auth = FirebaseAuth.instance;

  FirebaseFirestore firestore = FirebaseFirestore.instance;

  ExploreCubit({DiscoveryRepository? repository})
    : super(ExploreInitialState()) {
    if (repository != null) {
      this.repository = repository;
    }
  }

  List<DiscoveryProject> projects = [];

  String query = '';

  String? difficulty;

  ExploreSourceFilter sourceFilter = ExploreSourceFilter.all;

  bool githubUnavailable = false;

  bool devSyncUnavailable = false;

  bool hasLoadedData = false;

  int requestVersion = 0;
  StreamSubscription<List<ProjectModel>>? _liveProjects;

  Future<void> loadProjects() async {
    if (isClosed || state is ExploreLoadingState) return;

    final version = ++requestVersion;

    emit(ExploreLoadingState());

    try {
      await _liveProjects?.cancel();
      if (isClosed || version != requestVersion) return;
      final user = auth.currentUser;

      if (user == null || !user.emailVerified) {
        throw StateError('Verified account required.');
      }

      final uid = user.uid;

      final snapshot = await firestore.collection('users').doc(uid).get();

      if (!_isActive(uid, version)) return;

      final data = snapshot.data();

      if (data == null) {
        throw StateError('Developer profile not found.');
      }

      final rawSkills = data['skills'];

      final skills = rawSkills is List
          ? rawSkills.whereType<String>().toList()
          : <String>[];

      final result = await repository.discoverProjects(skills: skills);

      if (!_isActive(uid, version)) return;

      if (result.allSourcesUnavailable) {
        githubUnavailable = true;
        devSyncUnavailable = true;
        hasLoadedData = false;

        emit(ExploreErrorState('Project sources are unavailable.'));

        return;
      }

      projects = result.projects;

      githubUnavailable = result.githubUnavailable;

      devSyncUnavailable = result.devSyncUnavailable;

      hasLoadedData = true;

      _emitSuccess();
      _liveProjects = ProjectRepository(firestore: firestore, auth: auth)
          .watchOpenProjects()
          .listen(
            (native) {
              if (!_isActive(uid, version)) return;
              final external = projects.where((p) => p.isExternal).toList();
              projects = repository
                  .merge(
                    devSyncProjects: native
                        .map(DiscoveryProject.fromDevSync)
                        .toList(),
                    githubProjects: githubUnavailable ? null : external,
                  )
                  .projects;
              devSyncUnavailable = false;
              _emitSuccess();
            },
            onError: (Object error) {
              if (!_isActive(uid, version)) return;
              projects = projects.where((p) => p.isExternal).toList();
              devSyncUnavailable = true;
              _emitSuccess();
            },
          );
    } catch (error, stackTrace) {
      developer.log(
        'Explore loading failed.',
        name: 'ExploreCubit',
        error: error,
        stackTrace: stackTrace,
      );

      if (isClosed || version != requestVersion) return;

      emit(ExploreErrorState('Unable to load projects. Please try again.'));
    }
  }

  void search(String query) {
    if (isClosed) return;

    this.query = query;

    _emitSuccess();
  }

  void filterBySource(ExploreSourceFilter source) {
    if (isClosed) return;

    sourceFilter = source;

    _emitSuccess();
  }

  void filterByDifficulty(String? difficulty) {
    if (isClosed) return;

    this.difficulty = difficulty;

    _emitSuccess();
  }

  void clearFilters() {
    if (isClosed) return;

    query = '';

    sourceFilter = ExploreSourceFilter.all;

    difficulty = null;

    _emitSuccess();
  }

  Future<void> refresh() {
    return loadProjects();
  }

  void _emitSuccess() {
    if (isClosed || !hasLoadedData) return;

    emit(
      ExploreSuccessState(
        projects: projects,
        query: query,
        difficulty: difficulty,
        sourceFilter: sourceFilter,
        githubUnavailable: githubUnavailable,
        devSyncUnavailable: devSyncUnavailable,
      ),
    );
  }

  bool _isActive(String uid, int version) {
    return !isClosed &&
        requestVersion == version &&
        auth.currentUser?.uid == uid;
  }

  @override
  Future<void> close() async {
    requestVersion++;
    await _liveProjects?.cancel();
    return super.close();
  }
}
