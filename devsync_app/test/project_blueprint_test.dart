import 'package:flutter_test/flutter_test.dart';
import 'package:devsync/features/growth/models/skill_graph.dart';
import 'package:devsync/features/projects/presentation/widgets/project_blueprint_card.dart';

Map<String, dynamic> graph() => {
  'schemaVersion': 2,
  'title': 'Test graph',
  'insight': 'Test insight',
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
  test('repository identity accepts public GitHub repository URLs only', () {
    expect(
      ProjectBlueprintCard.repositoryName('https://github.com/owner/repo'),
      'owner/repo',
    );
    for (final url in [
      'http://github.com/owner/repo',
      'https://github.com.evil.test/owner/repo',
      'https://github.com/owner/repo/issues',
      'https://github.com/owner/repo?x=1',
    ]) {
      expect(ProjectBlueprintCard.repositoryName(url), isNull);
    }
  });
  test('blueprint source survives graph serialization', () {
    final data = graph()
      ..['blueprint'] = {
        'repository': 'owner/repo',
        'commit': List.filled(40, 'a').join(),
        'evidence': ['metadata', 'commit', 'README'],
      };
    final parsed = SkillGraph.fromJson(data);
    expect(parsed.blueprint!.repository, 'owner/repo');
    expect(parsed.toJson(), data);
  });
  test('career graph remains backward compatible', () {
    final data = graph();
    final parsed = SkillGraph.fromJson(data);
    expect(parsed.blueprint, isNull);
    expect(parsed.toJson(), data);
  });
  test('invalid source revision is rejected', () {
    final data = graph()
      ..['blueprint'] = {
        'repository': 'owner/repo',
        'commit': 'bad',
        'evidence': ['metadata', 'commit', 'README'],
      };
    expect(() => SkillGraph.fromJson(data), throwsFormatException);
  });
}
