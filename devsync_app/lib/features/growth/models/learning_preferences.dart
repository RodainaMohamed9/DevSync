/// The user's chosen learning scope. These labels are preferences, not proof
/// of proficiency, and never instructions to execute code.
class LearningPreferences {
  static const objectives = <String>[
    'Learn from fundamentals',
    'Build real applications',
    'Improve my existing skills',
    'Prepare for a developer role',
  ];

  final String mode, topic, language, objective;

  const LearningPreferences._(
    this.mode,
    this.topic,
    this.language,
    this.objective,
  );

  factory LearningPreferences.fromJson(Map<String, dynamic> json) {
    final mode = json['mode'];
    final objective = json['objective'];
    String label(Object? value, int max, {bool optional = false}) {
      if (optional && value == '') return '';
      if (value is! String ||
          value.trim().isEmpty ||
          value.trim().length > max ||
          RegExp(r'[\x00-\x1f\x7f]').hasMatch(value)) {
        throw const FormatException('Invalid learning topic.');
      }
      return value.trim();
    }

    if (json.keys.any(
          (key) => !['mode', 'topic', 'language', 'objective'].contains(key),
        ) ||
        mode is! String ||
        !['technology', 'concept'].contains(mode) ||
        objective is! String ||
        !objectives.contains(objective)) {
      throw const FormatException('Invalid learning preferences.');
    }
    final topic = label(json['topic'], 80);
    final language = label(
      json.containsKey('language') ? json['language'] : '',
      40,
      optional: true,
    );
    if (mode == 'concept' && language.isNotEmpty) {
      throw const FormatException('Concept paths do not require a language.');
    }
    return LearningPreferences._(mode, topic, language, objective);
  }

  Map<String, dynamic> toJson() => {
    'mode': mode,
    'topic': topic,
    'language': language,
    'objective': objective,
  };

  String get label => language.isEmpty ? topic : '$topic / $language';
  String get modeLabel =>
      mode == 'concept' ? 'Concept mastery' : 'Technology path';

  bool matches(LearningPreferences? other) =>
      other != null &&
      mode == other.mode &&
      topic == other.topic &&
      language == other.language &&
      objective == other.objective;
}
