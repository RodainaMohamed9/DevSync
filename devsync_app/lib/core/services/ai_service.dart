
import 'dart:convert';

import '../network/api_client.dart';

import '../../features/recommendations/models/recommendation_model.dart';
import '../../features/recommendations/models/recommendation_result.dart';

class AIService {
  final ApiClient _client;

  AIService({
    ApiClient? client,
  }) : _client = client ?? ApiClient();

  Future<RecommendationResult> getMatchingResult({
    required List<Map<String, dynamic>>
        candidateProjects,
  }) async {
    if (candidateProjects.isEmpty) {
      return const RecommendationResult(
        recommendations: [],
        source: RecommendationSource.none,
        promptVersion: '',
      );
    }

    final response = await _client.post(
      '/api/recommend',
      body: {
        'candidateProjects': candidateProjects,
      },
    );

    final raw = response['recommendations'];

    final dynamic parsed =
        raw is String ? jsonDecode(raw) : raw;

    if (parsed is! List) {
      throw const FormatException(
        'Invalid recommendations response.',
      );
    }

    final validIds = candidateProjects
        .map((project) => project['projectId'])
        .whereType<String>()
        .toSet();

    final seenIds = <String>{};
    final recommendations = <Recommendation>[];

    for (final item in parsed) {
      if (item is! Map<String, dynamic>) {
        continue;
      }

      final id = item['projectId'];
      final score = item['score'];
      final reason = item['reason'];

      if (id is! String ||
          !validIds.contains(id) ||
          score is! num ||
          !score.isFinite ||
          score < 0 ||
          score > 100 ||
          reason is! String ||
          reason.trim().isEmpty ||
          !seenIds.add(id)) {
        continue;
      }

      recommendations.add(
        Recommendation.fromJson(item),
      );
    }

    if (parsed.isNotEmpty &&
        recommendations.isEmpty) {
      throw const FormatException(
        'No valid recommendations received.',
      );
    }

    recommendations.sort(
      (a, b) => b.score.compareTo(a.score),
    );

    final source =
        RecommendationResult.parseSource(
      response['source'],
    );

    if (recommendations.isNotEmpty &&
        source == RecommendationSource.none) {
      throw const FormatException(
        'Unknown recommendation source.',
      );
    }

    return RecommendationResult(
      recommendations: List.unmodifiable(
        recommendations.take(5),
      ),

      source: source,

      promptVersion:
          response['promptVersion']?.toString() ?? '',

      fallbackReason:
          response['fallbackReason']?.toString(),

      cached: response['cached'] == true,
    );
  }

  // Compatibility with existing cubits.
  // The backend reads the actual profile from Firestore.

  Future<List<Recommendation>> getRecommendations({
    required Map<String, dynamic> developerProfile,
    required List<Map<String, dynamic>>
        candidateProjects,
  }) async {
    final result = await getMatchingResult(
      candidateProjects: candidateProjects,
    );

    return result.recommendations;
  }
}
