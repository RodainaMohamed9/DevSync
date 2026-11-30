import '../data/models/developer_match.dart';
import '../data/models/public_developer_model.dart';
import '../data/repositories/developer_repository.dart';

class DeveloperMatchingService {
  final DeveloperRepository _repository;

  DeveloperMatchingService({DeveloperRepository? repository})
    : _repository = repository ?? DeveloperRepository();

  static Set<String> _normalizeSkills(List<String> skills) {
    return skills
        .map((skill) => skill.trim().toLowerCase())
        .where((skill) => skill.isNotEmpty)
        .toSet();
  }

  Future<List<DeveloperMatch>> findMatches({
    required List<String> mySkills,
    int limit = 5,
  }) async {
    if (_normalizeSkills(mySkills).isEmpty) return [];
    final developers = await _repository.getDevelopers();
    return rankDevelopers(
      mySkills: mySkills,
      developers: developers,
      limit: limit,
    );
  }

  /// Pure ranking: independent of Firebase and the network.
  static List<DeveloperMatch> rankDevelopers({
    required List<String> mySkills,
    required Iterable<PublicDeveloperModel> developers,
    int limit = 5,
  }) {
    final ownSkills = _normalizeSkills(mySkills);
    if (ownSkills.isEmpty) return [];
    final matches = <DeveloperMatch>[];

    for (final developer in developers) {
      final developerSkills = _normalizeSkills(developer.skills);

      if (developerSkills.isEmpty) continue;

      final shared = ownSkills.intersection(developerSkills);

      if (shared.isEmpty) continue;

      final additional = developerSkills.difference(ownSkills);

      final combined = ownSkills.union(developerSkills);

      final score = (shared.length / combined.length * 100).round();

      final reason = [
        'Shared skills: ${shared.join(', ')}.',
        if (additional.isNotEmpty)
          'Additional skills: '
              '${additional.join(', ')}.',
      ].join(' ');

      matches.add(
        DeveloperMatch(
          developer: developer,
          score: score,
          reason: reason,
          sharedSkills: shared.toList(),
          additionalSkills: additional.toList(),
        ),
      );
    }

    matches.sort((a, b) {
      final comparison = b.score.compareTo(a.score);

      return comparison != 0
          ? comparison
          : a.developer.uid.compareTo(b.developer.uid);
    });

    return List.unmodifiable(matches.take(limit.clamp(1, 20).toInt()));
  }
}
