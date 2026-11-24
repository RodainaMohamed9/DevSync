
class Recommendation {
  final String projectId;
  final int score;
  final String reason;

  final List<String> matchedSkills;
  final List<String> missingSkills;

  const Recommendation({
    required this.projectId,
    required this.score,
    required this.reason,
    this.matchedSkills = const [],
    this.missingSkills = const [],
  });

  factory Recommendation.fromJson(
    Map<String, dynamic> json,
  ) {
    final score = json['score'];

    return Recommendation(
      projectId: json['projectId'] is String
          ? json['projectId'] as String
          : '',

      score: score is num && score.isFinite
          ? score.round().clamp(0, 100).toInt()
          : 0,

      reason: json['reason'] is String
          ? json['reason'] as String
          : '',

      matchedSkills: _parseSkills(
        json['matchedSkills'],
      ),

      missingSkills: _parseSkills(
        json['missingSkills'],
      ),
    );
  }

  static List<String> _parseSkills(dynamic value) {
    return value is List
        ? List.unmodifiable(
            value.whereType<String>(),
          )
        : const [];
  }

  Map<String, dynamic> toJson() {
    return {
      'projectId': projectId,
      'score': score,
      'reason': reason,
      'matchedSkills': matchedSkills,
      'missingSkills': missingSkills,
    };
  }
}
