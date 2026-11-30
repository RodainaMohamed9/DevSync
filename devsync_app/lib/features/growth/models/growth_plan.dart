String _requiredText(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Invalid legacy roadmap field: $key');
  }
  return value;
}

class GrowthStep {
  final String skill, reason, task;
  const GrowthStep({
    required this.skill,
    required this.reason,
    required this.task,
  });
  Map<String, dynamic> toJson() => {
    'skill': skill,
    'reason': reason,
    'task': task,
  };
  factory GrowthStep.fromJson(Map<String, dynamic> json) => GrowthStep(
    skill: _requiredText(json, 'skill'),
    reason: _requiredText(json, 'reason'),
    task: _requiredText(json, 'task'),
  );
}

class GrowthPlan {
  final String title, insight;
  final List<GrowthStep> steps;
  const GrowthPlan({
    required this.title,
    required this.insight,
    required this.steps,
  });
  Map<String, dynamic> toJson() => {
    'title': title,
    'insight': insight,
    'steps': steps.map((s) => s.toJson()).toList(),
  };
  factory GrowthPlan.fromJson(Map<String, dynamic> json) => GrowthPlan(
    title: _requiredText(json, 'title'),
    insight: _requiredText(json, 'insight'),
    steps: (json['steps'] as List)
        .map((s) => GrowthStep.fromJson(Map<String, dynamic>.from(s as Map)))
        .toList(growable: false),
  );
}
