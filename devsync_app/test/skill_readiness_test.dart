import 'package:flutter_test/flutter_test.dart';
import 'package:devsync/features/projects/domain/skill_readiness.dart';

void main() {
  test('normalizes and deduplicates requirements', () {
    final r = SkillReadiness.compare([' Dart ', 'dart', 'Flutter'], ['DART']);
    expect(r.percent, 50);
    expect(r.missing, ['Flutter']);
  });
  test('no requirements is not a zero score', () {
    expect(SkillReadiness.compare([], ['Dart']).percent, isNull);
  });
}
