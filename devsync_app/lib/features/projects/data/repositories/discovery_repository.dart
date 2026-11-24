
import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';

import '../models/discovery_project.dart';
import 'github_project_repository.dart';
import 'project_repository.dart';

class DiscoveryResult {
  final List<DiscoveryProject> projects;
  final bool devSyncUnavailable;
  final bool githubUnavailable;

  const DiscoveryResult({
    required this.projects,
    this.devSyncUnavailable = false,
    this.githubUnavailable = false,
  });

  bool get hasPartialFailure =>
      devSyncUnavailable || githubUnavailable;

  bool get allSourcesUnavailable =>
      devSyncUnavailable && githubUnavailable;

  List<DiscoveryProject> get devSyncProjects =>
      projects
          .where(
            (project) =>
                project.source == ProjectSource.devsync,
          )
          .toList();

  List<DiscoveryProject> get githubProjects =>
      projects
          .where(
            (project) =>
                project.source == ProjectSource.github,
          )
          .toList();
}

class DiscoveryRepository {
  final ProjectRepository _projectRepository;
  final GithubProjectRepository _githubRepository;
  final FirebaseAuth _auth;

  DiscoveryRepository({
    ProjectRepository? projectRepository,
    GithubProjectRepository? githubRepository,
    FirebaseAuth? auth,
  })  : _projectRepository =
            projectRepository ?? ProjectRepository(),
        _githubRepository =
            githubRepository ?? GithubProjectRepository(),
        _auth = auth ?? FirebaseAuth.instance;

  Future<DiscoveryResult> discoverProjects({
    required List<String> skills,
    int githubLimit = 20,
  }) async {
    final user = _auth.currentUser;

    if (user == null || !user.emailVerified) {
      throw StateError(
        'Verified account required.',
      );
    }

    final uid = user.uid;

    final results = await Future.wait([
      _loadDevSyncProjects(),
      _loadGithubProjects(
        skills: skills,
        limit: githubLimit,
      ),
    ]);

    if (_auth.currentUser?.uid != uid) {
      throw StateError(
        'Authentication session changed.',
      );
    }

    final devSyncProjects = results[0];
    final githubProjects = results[1];

    final uniqueProjects =
        <String, DiscoveryProject>{};

    final knownRepositories = <String>{};

    // DevSync projects have priority when the
    // same repository exists in both sources.

    for (final project
        in devSyncProjects ?? <DiscoveryProject>[]) {
      uniqueProjects[project.uniqueKey] = project;

      final repositoryKey =
          _repositoryKey(project.repositoryUrl);

      if (repositoryKey != null) {
        knownRepositories.add(repositoryKey);
      }
    }

    for (final project
        in githubProjects ?? <DiscoveryProject>[]) {
      final repositoryKey =
          _repositoryKey(project.repositoryUrl);

      if (repositoryKey != null &&
          !knownRepositories.add(repositoryKey)) {
        continue;
      }

      uniqueProjects.putIfAbsent(
        project.uniqueKey,
        () => project,
      );
    }

    return DiscoveryResult(
      projects: List.unmodifiable(
        uniqueProjects.values,
      ),
      devSyncUnavailable: devSyncProjects == null,
      githubUnavailable: githubProjects == null,
    );
  }

  Future<List<DiscoveryProject>?>
      _loadDevSyncProjects() async {
    try {
      final projects =
          await _projectRepository.getOpenProjects();

      return projects
          .map(DiscoveryProject.fromDevSync)
          .toList();
    } catch (error, stackTrace) {
      developer.log(
        'DevSync project discovery failed.',
        name: 'DiscoveryRepository',
        error: error,
        stackTrace: stackTrace,
      );

      return null;
    }
  }

  Future<List<DiscoveryProject>?>
      _loadGithubProjects({
    required List<String> skills,
    required int limit,
  }) async {
    try {
      final projects =
          await _githubRepository.discoverProjects(
        skills: skills,
        limit: limit,
      );

      return projects
          .map(DiscoveryProject.fromGithub)
          .toList();
    } catch (error, stackTrace) {
      developer.log(
        'GitHub project discovery failed.',
        name: 'DiscoveryRepository',
        error: error,
        stackTrace: stackTrace,
      );

      return null;
    }
  }

  String? _repositoryKey(String url) {
    final uri = Uri.tryParse(url);

    if (uri == null ||
        uri.host.toLowerCase() != 'github.com' ||
        uri.pathSegments.length < 2) {
      return null;
    }

    final owner =
        uri.pathSegments[0].toLowerCase();

    final repository = uri.pathSegments[1]
        .toLowerCase()
        .replaceFirst(RegExp(r'\.git$'), '');

    return '$owner/$repository';
  }
}
