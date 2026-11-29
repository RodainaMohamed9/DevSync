class GrowthStep {
  final String skill, reason, task;
  const GrowthStep({required this.skill, required this.reason, required this.task});
  factory GrowthStep.fromJson(Map<String, dynamic> json) => GrowthStep(
    skill: json['skill'] as String, reason: json['reason'] as String,
    task: json['task'] as String,
  );
}
class GrowthPlan {
  final String title, insight;
  final List<GrowthStep> steps;
  const GrowthPlan({required this.title, required this.insight, required this.steps});
  factory GrowthPlan.fromJson(Map<String, dynamic> json) => GrowthPlan(
    title: json['title'] as String, insight: json['insight'] as String,
    steps: (json['steps'] as List).map((s) => GrowthStep.fromJson(Map<String, dynamic>.from(s as Map))).toList(growable: false),
  );
}
