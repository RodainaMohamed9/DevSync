import 'dart:async';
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

  bool get hasPartialFailure => devSyncUnavailable || githubUnavailable;

  bool get allSourcesUnavailable => devSyncUnavailable && githubUnavailable;

  List<DiscoveryProject> get devSyncProjects => projects
      .where((project) => project.source == ProjectSource.devsync)
      .toList();

  List<DiscoveryProject> get githubProjects => projects
      .where((project) => project.source == ProjectSource.github)
      .toList();
}

class _CacheEntry {
  final String key;
  final List<DiscoveryProject> projects;
  final DateTime loadedAt;

  const _CacheEntry({
    required this.key,
    required this.projects,
    required this.loadedAt,
  });

  bool isFresh(String expectedKey, Duration ttl) {
    return key == expectedKey && DateTime.now().difference(loadedAt) < ttl;
  }
}

class DiscoveryRepository {
  static final DiscoveryRepository instance = DiscoveryRepository();

  static const Duration _devSyncTtl = Duration(minutes: 2);
  static const Duration _githubTtl = Duration(minutes: 10);

  final ProjectRepository _projectRepository;
  final GithubProjectRepository _githubRepository;
  final FirebaseAuth _auth;

  final Map<ProjectSource, _CacheEntry> _cache = {};
  final Map<String, Future<List<DiscoveryProject>?>> _pending = {};

  DiscoveryRepository({
    ProjectRepository? projectRepository,
    GithubProjectRepository? githubRepository,
    FirebaseAuth? auth,
  }) : _projectRepository = projectRepository ?? ProjectRepository(),
       _githubRepository = githubRepository ?? GithubProjectRepository(),
       _auth = auth ?? FirebaseAuth.instance;

  String get _verifiedUid {
    final user = _auth.currentUser;

    if (user == null || !user.emailVerified) {
      throw StateError('Verified account required.');
    }

    return user.uid;
  }

  void clearCache() {
    _cache.clear();
  }

  Future<List<DiscoveryProject>?> loadDevSyncProjects({
    bool forceRefresh = false,
  }) async {
    final uid = _verifiedUid;

    return _load(
      source: ProjectSource.devsync,
      key: uid,
      ttl: _devSyncTtl,
      forceRefresh: forceRefresh,
      fetch: () async {
        final projects = await _projectRepository.getOpenProjects();

        return projects.map(DiscoveryProject.fromDevSync).toList();
      },
    );
  }

  Future<List<DiscoveryProject>?> loadGithubProjects({
    required List<String> skills,
    int limit = 20,
    bool forceRefresh = false,
  }) async {
    final uid = _verifiedUid;

    final normalizedSkills =
        skills
            .map((skill) => skill.trim().toLowerCase())
            .where((skill) => skill.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    return _load(
      source: ProjectSource.github,
      key: '$uid|$limit|${normalizedSkills.join(',')}',
      ttl: _githubTtl,
      forceRefresh: forceRefresh,
      fetch: () async {
        final projects = await _githubRepository.discoverProjects(
          skills: skills,
          limit: limit,
        );

        return projects.map(DiscoveryProject.fromGithub).toList();
      },
    );
  }

  Future<DiscoveryResult> discoverProjects({
    required List<String> skills,
    int githubLimit = 20,
    bool forceRefresh = false,
  }) async {
    final uid = _verifiedUid;

    final results = await Future.wait<List<DiscoveryProject>?>([
      loadDevSyncProjects(forceRefresh: forceRefresh),
      loadGithubProjects(
        skills: skills,
        limit: githubLimit,
        forceRefresh: forceRefresh,
      ),
    ]);

    if (_auth.currentUser?.uid != uid) {
      throw StateError('Authentication session changed.');
    }

    return merge(devSyncProjects: results[0], githubProjects: results[1]);
  }

  DiscoveryResult merge({
    required List<DiscoveryProject>? devSyncProjects,
    required List<DiscoveryProject>? githubProjects,
  }) {
    final uniqueProjects = <String, DiscoveryProject>{};
    final knownRepositories = <String>{};

    for (final project in devSyncProjects ?? <DiscoveryProject>[]) {
      uniqueProjects[project.uniqueKey] = project;

      final repositoryKey = _repositoryKey(project.repositoryUrl);

      if (repositoryKey != null) {
        knownRepositories.add(repositoryKey);
      }
    }

    for (final project in githubProjects ?? <DiscoveryProject>[]) {
      final repositoryKey = _repositoryKey(project.repositoryUrl);

      if (repositoryKey != null && !knownRepositories.add(repositoryKey)) {
        continue;
      }

      uniqueProjects.putIfAbsent(project.uniqueKey, () => project);
    }

    return DiscoveryResult(
      projects: List.unmodifiable(uniqueProjects.values),
      devSyncUnavailable: devSyncProjects == null,
      githubUnavailable: githubProjects == null,
    );
  }

  Future<List<DiscoveryProject>?> _load({
    required ProjectSource source,
    required String key,
    required Duration ttl,
    required bool forceRefresh,
    required Future<List<DiscoveryProject>> Function() fetch,
  }) {
    final cached = _cache[source];

    if (!forceRefresh && cached != null && cached.isFresh(key, ttl)) {
      return Future.value(cached.projects);
    }

    final pendingKey = '${source.name}:$key';

    return _pending.putIfAbsent(
      pendingKey,
      () => _fetchAndCache(
        source: source,
        key: key,
        pendingKey: pendingKey,
        fetch: fetch,
      ),
    );
  }

  Future<List<DiscoveryProject>?> _fetchAndCache({
    required ProjectSource source,
    required String key,
    required String pendingKey,
    required Future<List<DiscoveryProject>> Function() fetch,
  }) async {
    final uid = _auth.currentUser?.uid;

    try {
      final projects = List<DiscoveryProject>.unmodifiable(await fetch());

      if (_auth.currentUser?.uid == uid) {
        _cache[source] = _CacheEntry(
          key: key,
          projects: projects,
          loadedAt: DateTime.now(),
        );
      }

      return projects;
    } catch (error, stackTrace) {
      developer.log(
        '${source.name} project discovery failed.',
        name: 'DiscoveryRepository',
        error: error,
        stackTrace: stackTrace,
      );

      return null;
    } finally {
      _pending.remove(pendingKey);
    }
  }

  String? _repositoryKey(String url) {
    final uri = Uri.tryParse(url);

    if (uri == null ||
        uri.host.toLowerCase() != 'github.com' ||
        uri.pathSegments.length < 2) {
      return null;
    }

    final owner = uri.pathSegments[0].toLowerCase();

    final repository = uri.pathSegments[1].toLowerCase().replaceFirst(
      RegExp(r'\.git$'),
      '',
    );

    return '$owner/$repository';
  }
}
