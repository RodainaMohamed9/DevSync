
import 'public_developer_model.dart';

class DeveloperMatch {
  final PublicDeveloperModel developer;

  final int score;
  final String reason;

  final List<String> sharedSkills;
  final List<String> additionalSkills;

  const DeveloperMatch({
    required this.developer,
    required this.score,
    required this.reason,
    required this.sharedSkills,
    required this.additionalSkills,
  });
}
