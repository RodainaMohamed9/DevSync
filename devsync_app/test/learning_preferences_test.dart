import 'package:flutter_test/flutter_test.dart';
import 'package:devsync/features/growth/models/learning_preferences.dart';
import 'package:devsync/features/growth/models/learning_catalog.dart';
import 'package:devsync/features/growth/models/skill_graph.dart';

const selection = <String, dynamic>{
  'mode': 'technology',
  'topic': 'Flutter',
  'language': 'Dart',
  'objective': 'Build real applications',
};
Map<String, dynamic> graph() => {
  'schemaVersion': 2,
  'title': 'Example',
  'insight': 'Example insight',
  'steps': List.generate(
    8,
    (i) => {
      'id': 'n$i',
      'skill': 'Skill $i',
      'reason': 'Reason',
      'task': 'Task',
      'dependencies': <String>[if (i > 0) 'n${i - 1}'],
      'objectives': ['First', 'Second'],
    },
  ),
};
void main() {
  test('technology and language survive graph serialization', () {
    final raw = graph()..['learning'] = selection;
    final parsed = SkillGraph.fromJson(raw);
    expect(parsed.learning!.label, 'Flutter / Dart');
    expect(parsed.toJson(), raw);
  });
  test('concept metadata persists and old graphs stay readable', () {
    final raw = graph()
      ..['learning'] = {
        ...selection,
        'mode': 'concept',
        'topic': 'System Design',
        'language': '',
      };
    final parsed = SkillGraph.fromJson(raw);
    expect(parsed.learning!.modeLabel, 'Concept mastery');
    expect(parsed.toJson(), raw);
    expect(SkillGraph.fromJson(graph()).learning, isNull);
  });
  test('invalid learning metadata fails validation', () {
    for (final invalid in [
      {...selection, 'topic': ''},
      {...selection, 'objective': 'unknown'},
      {...selection, 'mode': 'blueprint'},
      {...selection, 'language': 42},
      {...selection, 'mode': 'concept'},
      {...selection, 'topic': List.filled(81, 'x').join()},
    ]) {
      expect(
        () => LearningPreferences.fromJson(invalid),
        throwsFormatException,
      );
    }
  });
  test('matching detects an older backend or altered selection', () {
    final prefs = LearningPreferences.fromJson(selection);
    expect(prefs.matches(null), isFalse);
    expect(
      prefs.matches(
        LearningPreferences.fromJson({...selection, 'topic': 'React'}),
      ),
      isFalse,
    );
    expect(prefs.matches(LearningPreferences.fromJson(selection)), isTrue);
  });
  test('catalog distinguishes native and cross-platform stacks', () {
    final mobile = LearningCatalog.fields['Mobile Development']!;
    expect(mobile['Flutter'], 'Dart');
    expect(mobile['Android Native'], 'Kotlin');
    expect(mobile['iOS Native'], 'Swift');
    expect(
      LearningCatalog.fields['Frontend Development']!.keys,
      containsAll(['React', 'Angular']),
    );
  });
}
