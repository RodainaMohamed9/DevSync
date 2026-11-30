import 'package:devsync/core/config/backend_config.dart';
import 'package:devsync/features/recommendations/models/recommendation_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Backend URL defaults to HTTPS production unless overridden', () {
    const override = String.fromEnvironment('BACKEND_URL');
    expect(
      BackendConfig.baseUrl,
      override.trim().isEmpty ? BackendConfig.productionUrl : override.trim(),
    );
    expect(Uri.parse(BackendConfig.productionUrl).scheme, 'https');
  });

  test('Recommendation parses actual score and skill lists', () {
    final result = Recommendation.fromJson({
      'projectId': 'devsync:example',
      'score': 73,
      'reason': 'Shared skills',
      'matchedSkills': ['Dart'],
      'missingSkills': ['SQL'],
    });
    expect(result.score, 73);
    expect(result.matchedSkills, ['Dart']);
    expect(result.missingSkills, ['SQL']);
  });

  test('Recommendation model clamps out-of-range scores', () {
    expect(Recommendation.fromJson({'score': 120}).score, 100);
    expect(Recommendation.fromJson({'score': -1}).score, 0);
  });
}
