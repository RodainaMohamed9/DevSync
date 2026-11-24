
import 'recommendation_model.dart';

enum RecommendationSource {
  gemini,
  ruleBased,
  none,
}

class RecommendationResult {
  final List<Recommendation> recommendations;

  final RecommendationSource source;

  final String promptVersion;
  final String? fallbackReason;

  final bool cached;

  const RecommendationResult({
    required this.recommendations,
    required this.source,
    required this.promptVersion,
    this.fallbackReason,
    this.cached = false,
  });

  bool get isAiPowered =>
      source == RecommendationSource.gemini;

  bool get isFallback =>
      source == RecommendationSource.ruleBased;

  String get sourceLabel {
    switch (source) {
      case RecommendationSource.gemini:
        return 'AI-powered recommendations';

      case RecommendationSource.ruleBased:
        return 'Skill-based recommendations';

      case RecommendationSource.none:
        return 'No recommendations available';
    }
  }

  static RecommendationSource parseSource(
    dynamic value,
  ) {
    switch (value) {
      case 'gemini':
        return RecommendationSource.gemini;

      case 'rule_based':
        return RecommendationSource.ruleBased;

      default:
        return RecommendationSource.none;
    }
  }
}
