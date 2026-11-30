import 'package:flutter_test/flutter_test.dart';
import 'package:devsync/features/growth/models/skill_graph.dart';

Map<String, dynamic> fixture() => {
  'schemaVersion': 2,
  'title': 'Test',
  'insight': 'Test',
  'steps': List.generate(
    8,
    (i) => {
      'id': 'n$i',
      'skill': 'Skill $i',
      'reason': 'Reason',
      'task': 'Task',
      'dependencies': <String>[if (i > 0) 'n${i - 1}'],
      'objectives': ['One', 'Two'],
    },
  ),
};
void main() {
  test('progress and prerequisites', () {
    final saved = SavedSkillGraph.fromJson({
      'revision': 'test',
      'goal': 'Mobile Development',
      'plan': fixture(),
      'completed': {
        'n0': [0, 1],
      },
    });
    expect(saved.progress, 2 / 16);
    expect(saved.isAvailable(saved.graph.nodes[1]), true);
    expect(saved.isAvailable(saved.graph.nodes[2]), false);
  });
  test('rejects missing text', () {
    final data = fixture()..remove('title');
    expect(() => SkillGraph.fromJson(data), throwsFormatException);
  });
  test('graph round trips without changing milestones', () {
    final graph = SkillGraph.fromJson(fixture());
    expect(graph.toJson(), fixture());
  });
  test('rejects unknown dependency', () {
    final data = fixture();
    (data['steps'] as List)[0]['dependencies'] = ['unknown'];
    expect(() => SkillGraph.fromJson(data), throwsFormatException);
  });
  test('rejects old schema', () {
    expect(
      () => SkillGraph.fromJson(fixture()..['schemaVersion'] = 1),
      throwsFormatException,
    );
  });
  test('invalid completion indexes cannot inflate progress', () {
    final saved = SavedSkillGraph.fromJson({
      'revision': 'test',
      'goal': 'Mobile Development',
      'plan': fixture(),
      'completed': {
        'n0': [0, 0, 99, -1],
        'unknown': [0, 1],
      },
    });
    expect(saved.progress, 1 / 16);
    expect(saved.isAvailable(saved.graph.nodes[1]), isFalse);
  });
}
