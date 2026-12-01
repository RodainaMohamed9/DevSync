import 'learning_preferences.dart';

String _text(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Invalid roadmap field: $key');
  }
  return value;
}

class SkillNode {
  final String id, skill, reason, task;
  final List<String> dependencies, objectives;
  SkillNode.fromJson(Map<String, dynamic> json)
    : id = _text(json, 'id'),
      skill = _text(json, 'skill'),
      reason = _text(json, 'reason'),
      task = _text(json, 'task'),
      dependencies = List.unmodifiable(
        List<String>.from(json['dependencies'] as List),
      ),
      objectives = List.unmodifiable(
        List<String>.from(json['objectives'] as List),
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'skill': skill,
    'reason': reason,
    'task': task,
    'dependencies': dependencies,
    'objectives': objectives,
  };
}

class BlueprintSource {
  final String repository, commit;
  final List<String> evidence;
  BlueprintSource.fromJson(Map<String, dynamic> json)
    : repository = _text(json, 'repository'),
      commit = _text(json, 'commit'),
      evidence = List.unmodifiable(
        List<String>.from(json['evidence'] as List),
      ) {
    if (!RegExp(r'^[A-Za-z0-9-]{1,39}/[A-Za-z0-9_.-]{1,100}$')
            .hasMatch(repository) ||
        repository.split('/').any((s) => s == '.' || s == '..') ||
        !RegExp(r'^[a-f0-9]{40}$').hasMatch(commit) ||
        evidence.length < 3 ||
        !evidence.contains('metadata') ||
        !evidence.contains('commit')) {
      throw const FormatException('Invalid blueprint source');
    }
  }
  Map<String, dynamic> toJson() => {
    'repository': repository,
    'commit': commit,
    'evidence': evidence,
  };
}

class SkillGraph {
  final String title, insight;
  final BlueprintSource? blueprint;
  final LearningPreferences? learning;
  final List<SkillNode> nodes;
  SkillGraph.fromJson(Map<String, dynamic> json)
    : title = _text(json, 'title'),
      insight = _text(json, 'insight'),
      blueprint = json['blueprint'] == null
          ? null
          : BlueprintSource.fromJson(
              Map<String, dynamic>.from(json['blueprint'] as Map),
            ),
      learning = json['learning'] == null
          ? null
          : LearningPreferences.fromJson(
              Map<String, dynamic>.from(json['learning'] as Map),
            ),
      nodes = List.unmodifiable(
        (json['steps'] as List).map(
          (n) => SkillNode.fromJson(Map<String, dynamic>.from(n as Map)),
        ),
      ) {
    if (learning != null && blueprint != null) {
      throw const FormatException('Conflicting roadmap sources.');
    }
    if (json['schemaVersion'] != 2 || nodes.length < 8 || nodes.length > 15) {
      throw const FormatException('Invalid skill graph');
    }
    final seen = <String>{};
    for (final node in nodes) {
      if (seen.contains(node.id) ||
          node.dependencies.toSet().length != node.dependencies.length ||
          !seen.containsAll(node.dependencies) ||
          node.objectives.length < 2 ||
          node.objectives.length > 4) {
        throw const FormatException('Invalid graph dependencies');
      }
      seen.add(node.id);
    }
  }
  Map<String, dynamic> toJson() => {
    'schemaVersion': 2,
    'title': title,
    'insight': insight,
    'steps': nodes.map((n) => n.toJson()).toList(),
    if (blueprint != null) 'blueprint': blueprint!.toJson(),
    if (learning != null) 'learning': learning!.toJson(),
  };
}

class SavedSkillGraph {
  final String revision, goal;
  final SkillGraph graph;
  final Map<String, Set<int>> completed;
  SavedSkillGraph.fromJson(Map<String, dynamic> json)
    : revision = _text(json, 'revision'),
      goal = _text(json, 'goal'),
      graph = SkillGraph.fromJson(
        Map<String, dynamic>.from(json['plan'] as Map),
      ),
      completed = Map.unmodifiable(
        (json['completed'] as Map).map(
          (key, value) => MapEntry(
            key as String,
            Set<int>.unmodifiable(List<int>.from(value as List)),
          ),
        ),
      );
  bool isComplete(SkillNode node) => List.generate(
    node.objectives.length,
    (i) => i,
  ).every((i) => completed[node.id]?.contains(i) ?? false);
  bool isAvailable(SkillNode node) => node.dependencies.every(
    (id) => isComplete(graph.nodes.firstWhere((n) => n.id == id)),
  );
  double get progress {
    final total = graph.nodes.fold<int>(
      0,
      (sum, n) => sum + n.objectives.length,
    );
    final done = graph.nodes.fold<int>(
      0,
      (sum, n) =>
          sum +
          List.generate(
            n.objectives.length,
            (i) => i,
          ).where((i) => completed[n.id]?.contains(i) ?? false).length,
    );
    return total == 0 ? 0 : done / total;
  }
}
