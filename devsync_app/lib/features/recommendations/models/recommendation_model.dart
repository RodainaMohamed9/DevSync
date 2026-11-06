class Recommendation {
  final String projectId;
  final int score;
  final String reason;

  Recommendation({
    required this.projectId,
    required this.score,
    required this.reason,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    return Recommendation(
      projectId: json['projectId'] ?? '',
      score: json['score'] ?? 0,
      reason: json['reason'] ?? 'No reason provided',
    );
  }
}
