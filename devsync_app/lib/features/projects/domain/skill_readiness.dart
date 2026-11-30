class SkillReadiness {
  final List<String> matched, missing;
  const SkillReadiness._(this.matched, this.missing);
  static String normalize(String value) => value.trim().toLowerCase();
  factory SkillReadiness.compare(List<String> required, List<String> owned) {
    final known = owned.map(normalize).toSet();
    final unique = <String, String>{};
    for (final skill in required) {
      if (normalize(skill).isNotEmpty) {
        unique.putIfAbsent(normalize(skill), () => skill.trim());
      }
    }
    return SkillReadiness._(
      List.unmodifiable(
        unique.values.where((s) => known.contains(normalize(s))),
      ),
      List.unmodifiable(
        unique.values.where((s) => !known.contains(normalize(s))),
      ),
    );
  }
  int? get percent => matched.isEmpty && missing.isEmpty
      ? null
      : (100 * matched.length / (matched.length + missing.length)).round();
}
