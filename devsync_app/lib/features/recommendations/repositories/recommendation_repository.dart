import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final DiscoveryRepository _discoveryRepository;
  final AIService _aiService;

  static final RecommendationRepository instance =
  RecommendationRepository();

  final Map<String, Future<RecommendationBundle>> _pending = {};

  RecommendationRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    DiscoveryRepository? discoveryRepository,
    AIService? aiService,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _discoveryRepository =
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
          () => _loadAndClearPending(uid),
    );
  }

  Future<RecommendationBundle> _loadAndClearPending(String uid) async {
    try {
      return await _loadRecommendations(uid);
    } finally {
      _pending.remove(uid);
    }
  }

  Future<RecommendationBundle> _loadRecommendations(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .get();

    final data = snapshot.data();

    if (data == null) {
      throw StateError('Developer profile not found.');
    }

    final skills = data['skills'] is List
        ? (data['skills'] as List).whereType<String>().toList()
        : <String>[];

    final discovery = await _discoveryRepository.discoverProjects(
      skills: skills,
    );

    _checkAuthentication(uid);

    if (discovery.allSourcesUnavailable) {
      throw StateError(
        'Project sources are temporarily unavailable.',
      );
    }

    final result = await _getRecommendationResult(
      skills: skills,
      projects: discovery.projects,
    );

    _checkAuthentication(uid);

    final matches = _buildMatches(
      projects: discovery.projects,
      recommendations: result.recommendations,
    );

    return RecommendationBundle(
      matches: List.unmodifiable(matches),
      result: result,
      discovery: discovery,
    );
  }

  Future<RecommendationResult> _getRecommendationResult({
    required List<String> skills,
    required List<DiscoveryProject> projects,
  }) async {
    try {
      return await _aiService.getMatchingResult(
        candidateProjects: projects
            .map((project) => project.toAIMap())
            .toList(),
      );
    } catch (_) {
      return _buildLocalRecommendations(
        skills: skills,
        projects: projects,
      );
    }
  }

  List<MatchedProject> _buildMatches({
    required List<DiscoveryProject> projects,
    required List<Recommendation> recommendations,
  }) {
    final projectsById = {
      for (final project in projects) project.uniqueKey: project,
    };

    final matches = <MatchedProject>[];

    for (final recommendation in recommendations) {
      final project = projectsById[recommendation.projectId];

      if (project == null) continue;

      matches.add(
        MatchedProject(
          project: project,
          recommendation: recommendation,
        ),
      );
    }

    return matches;
  }

  RecommendationResult _buildLocalRecommendations({
    required List<String> skills,
    required List<DiscoveryProject> projects,
  }) {
    final developerSkills = skills
        .map((skill) => skill.trim().toLowerCase())
        .where((skill) => skill.isNotEmpty)
        .toSet();

    final recommendations = projects.map((project) {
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
          : (matchedSkills.length / requiredSkills.length * 100).round();

      final reason = _getMatchingReason(
        requiredSkills: requiredSkills,
        matchedSkills: matchedSkills,
      );

      return Recommendation(
        projectId: project.uniqueKey,
        score: score,
        reason: reason,
        matchedSkills: matchedSkills,
        missingSkills: missingSkills,
      );
    }).toList();

    recommendations.sort((first, second) {
      final scoreComparison = second.score.compareTo(first.score);

      if (scoreComparison != 0) return scoreComparison;

      return first.projectId.compareTo(second.projectId);
    });

    return RecommendationResult(
      recommendations: List.unmodifiable(recommendations.take(5)),
      source: RecommendationSource.ruleBased,
      promptVersion: 'devsync-local-matching-v1',
      fallbackReason: 'backend_unavailable',
    );
  }

  String _getMatchingReason({
    required Set<String> requiredSkills,
    required List<String> matchedSkills,
  }) {
    if (requiredSkills.isEmpty) {
      return 'Project skill requirements are unavailable.';
    }

    if (matchedSkills.isEmpty) {
      return 'No direct skill overlap was found.';
    }

    return 'Matching skills: ${matchedSkills.join(', ')}.';
  }

  void _checkAuthentication(String uid) {
    if (_auth.currentUser?.uid != uid) {
      throw StateError('Authentication session changed.');
    }
  }
}