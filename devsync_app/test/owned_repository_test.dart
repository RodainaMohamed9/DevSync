import 'package:flutter_test/flutter_test.dart';
import 'package:devsync/core/services/owned_repositories_service.dart';

void main() {
  Map<String, dynamic> repo({
    String url = 'https://github.com/dev/project',
    bool isPrivate = false,
  }) => {
    'name': 'project',
    'html_url': url,
    'private': isPrivate,
    'language': 'Dart',
    'description': null,
  };
  test('parses repository visibility and language', () {
    expect(OwnedRepository.parse(repo())?.isPrivate, false);
    expect(OwnedRepository.parse(repo(isPrivate: true))?.isPrivate, true);
    expect(OwnedRepository.parse(repo())?.language, 'Dart');
  });
  test('rejects arbitrary URLs and unknown visibility', () {
    for (final url in [
      'http://github.com/dev/project',
      'https://evil.test/dev/project',
      'https://github.com/dev/project?secret=x',
      'https://github.com/dev/project/extra',
    ]) {
      expect(OwnedRepository.parse(repo(url: url)), isNull);
    }
    expect(OwnedRepository.parse({...repo(), 'private': null}), isNull);
  });
}
