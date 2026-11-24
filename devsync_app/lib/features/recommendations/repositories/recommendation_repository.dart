
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/services/ai_service.dart';
import '../../projects/data/models/discovery_project.dart';
import '../../projects/data/repositories/discovery_repository.dart';

import '../models/recommendation_model.dart';
import '../models/recommendation_result.dart';

class MatchedProject {
  final DiscoveryProject project;
  final Recommendation recommendation;

  const MatchedProject({
    required this.project,
    required this.recommendation,
  });
}

class RecommendationBundle {
  final List<MatchedProject> matches;
  final RecommendationResult result;
  final DiscoveryResult discovery;

  const RecommendationBundle({
    required this.matches,
    required this.result,
    required this.discovery,
  });
}

class RecommendationRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final DiscoveryRepository _discoveryRepository;
  final AIService _aiService;

  static final RecommendationRepository instance =
      RecommendationRepository();

  final Map<String, Future<RecommendationBundle>>
      _pending = {};

  RecommendationRepository({
    DiscoveryRepository? discoveryRepository,
    AIService? aiService,
  })  : _discoveryRepository =
            discoveryRepository ?? DiscoveryRepository(),
        _aiService = aiService ?? AIService();

  Future<RecommendationBundle> getRecommendations() {
    final user = _auth.currentUser;

    if (user == null || !user.emailVerified) {
      return Future.error(
        StateError('Verified account required.'),
      );
    }

    final uid = user.uid;

    return _pending.putIfAbsent(
      uid,
      () async {
        try {
          return await _loadRecommendations(uid);
        } finally {
          _pending.remove(uid);
        }
      },
    );
  }

  Future<RecommendationBundle> _loadRecommendations(
    String uid,
  ) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .get();

    final data = snapshot.data();

    if (data == null) {
      throw StateError('Developer profile not found.');
    }

    final skills = data['skills'] is List
        ? (data['skills'] as List)
            .whereType<String>()
            .toList()
        : <String>[];

    final discovery =
        await _discoveryRepository.discoverProjects(
      skills: skills,
    );

    if (_auth.currentUser?.uid != uid) {
      throw StateError('Authentication session changed.');
    }

    if (discovery.allSourcesUnavailable) {
      throw StateError(
        'Project sources are temporarily unavailable.',
      );
    }

    final candidates = discovery.projects;

    RecommendationResult result;

    try {
      result = await _aiService.getMatchingResult(
        candidateProjects: candidates
            .map((project) => project.toAIMap())
            .toList(),
      );
    } catch (_) {
      result = _localFallback(
        skills: skills,
        projects: candidates,
      );
    }

    if (_auth.currentUser?.uid != uid) {
      throw StateError('Authentication session changed.');
    }

    final projectsById = {
      for (final project in candidates)
        project.uniqueKey: project,
    };

    final matches = <MatchedProject>[];

    for (final recommendation
        in result.recommendations) {
      final project =
          projectsById[recommendation.projectId];

      if (project == null) continue;

      matches.add(
        MatchedProject(
          project: project,
          recommendation: recommendation,
        ),
      );
    }

    return RecommendationBundle(
      matches: List.unmodifiable(matches),
      result: result,
      discovery: discovery,
    );
  }

  RecommendationResult _localFallback({
    required List<String> skills,
    required List<DiscoveryProject> projects,
  }) {
    final developerSkills = skills
        .map((skill) => skill.trim().toLowerCase())
        .where((skill) => skill.isNotEmpty)
        .toSet();

    final recommendations = <Recommendation>[];

    for (final project in projects) {
      final requiredSkills = project.requiredSkills
          .map((skill) => skill.trim().toLowerCase())
          .where((skill) => skill.isNotEmpty)
          .toSet();

      final matchedSkills = requiredSkills
          .intersection(developerSkills)
          .toList();

      final missingSkills = requiredSkills
          .difference(developerSkills)
          .toList();

      final score = requiredSkills.isEmpty
          ? 0
          : (
              matchedSkills.length /
              requiredSkills.length *
              100
            ).round();

      final reason = requiredSkills.isEmpty
          ? 'Project skill requirements are unavailable.'
          : matchedSkills.isEmpty
              ? 'No direct skill overlap was found.'
              : 'Matching skills: '
                  '${matchedSkills.join(', ')}.';

      recommendations.add(
        Recommendation(
          projectId: project.uniqueKey,
          score: score,
          reason: reason,
          matchedSkills: matchedSkills,
          missingSkills: missingSkills,
        ),
      );
    }

    recommendations.sort((a, b) {
      final comparison = b.score.compareTo(a.score);

      return comparison != 0
          ? comparison
          : a.projectId.compareTo(b.projectId);
    });

    return RecommendationResult(
      recommendations: List.unmodifiable(
        recommendations.take(5),
      ),
      source: RecommendationSource.ruleBased,
      promptVersion: 'devsync-local-matching-v1',
      fallbackReason: 'backend_unavailable',
    );
  }
}
