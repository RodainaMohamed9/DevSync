import 'package:devsync/features/developers/data/models/public_developer_model.dart';
import 'package:devsync/features/developers/services/developer_matching_service.dart';
import 'package:flutter_test/flutter_test.dart';

PublicDeveloperModel developer(String uid, List<String> skills) =>
    PublicDeveloperModel.fromMap(uid, {'skills': skills});

void main() {
  test('normalizes skills and calculates Jaccard overlap', () {
    final result = DeveloperMatchingService.rankDevelopers(
      mySkills: [' Dart ', 'dart', 'Flutter'],
      developers: [
        developer('a', ['DART', 'SQL', '']),
      ],
    ).single;
    expect(result.score, 33);
    expect(result.sharedSkills, ['dart']);
    expect(result.additionalSkills, ['sql']);
    expect(result.reason, contains('Additional skills: sql'));
  });
  test('excludes unrelated and empty profiles', () {
    expect(
      DeveloperMatchingService.rankDevelopers(
        mySkills: ['Dart'],
        developers: [
          developer('a', ['SQL']),
          developer('b', []),
        ],
      ),
      isEmpty,
    );
  });
  test('empty user skills produce no matches', () {
    expect(
      DeveloperMatchingService.rankDevelopers(
        mySkills: [' '],
        developers: [
          developer('a', ['Dart']),
        ],
      ),
      isEmpty,
    );
  });
  test('sorts by score then uid and honors limit', () {
    final result = DeveloperMatchingService.rankDevelopers(
      mySkills: ['Dart'],
      limit: 2,
      developers: [
        developer('z', ['Dart']),
        developer('b', ['Dart', 'SQL']),
        developer('a', ['Dart']),
      ],
    );
    expect(result.map((m) => m.developer.uid).toList(), ['a', 'z']);
  });
}
