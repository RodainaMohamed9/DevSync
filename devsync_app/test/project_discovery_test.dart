import 'package:devsync/features/projects/data/models/discovery_project.dart';
import 'package:devsync/features/projects/data/models/github_project_model.dart';
import 'package:devsync/features/projects/data/models/project_model.dart';
import 'package:devsync/features/saved/data/models/saved_project_model.dart';
import 'package:flutter_test/flutter_test.dart';

GithubProjectModel github([String url = 'https://github.com/example/repo']) =>
    GithubProjectModel.fromJson({
      'projectId': 'github_123',
      'title': 'Repo',
      'repositoryUrl': url,
      'requiredSkills': ['Dart', 42],
      'stars': -5,
    });
DiscoveryProject native(String status, {String owner = 'owner'}) =>
    DiscoveryProject.fromDevSync(
      ProjectModel.fromMap({
        'ownerId': owner,
        'title': 'Project',
        'status': status,
      }, 'github_123'),
    );

void main() {
  test('valid GitHub project normalizes malformed optional fields', () {
    expect(github().isValid, isTrue);
    expect(github().requiredSkills, ['Dart']);
    expect(github().stars, 0);
  });
  test('rejects untrusted and malformed repository URLs', () {
    for (final url in [
      'http://github.com/example/repo',
      'https://github.com.example.org/example/repo',
      'https://github.com/example/repo?x=1',
      'https://github.com/example/repo/issues',
    ]) {
      expect(github(url).isValid, isFalse, reason: url);
    }
  });
  test('external projects cannot receive DevSync collaboration requests', () {
    final p = DiscoveryProject.fromGithub(github());
    expect(p.isExternal, isTrue);
    expect(p.canSendRequest, isFalse);
    expect(p.toAIMap()['projectId'], 'github:github_123');
  });
  test('only open native projects with an owner permit requests', () {
    expect(native('open').canSendRequest, isTrue);
    expect(native('closed').canSendRequest, isFalse);
    expect(native('open', owner: '').canSendRequest, isFalse);
  });
  test('saved keys distinguish sources', () {
    final internal = native('open');
    final external = DiscoveryProject.fromGithub(github());
    expect(
      SavedProjectModel.documentId(internal.uniqueKey),
      isNot(SavedProjectModel.documentId(external.uniqueKey)),
    );
    expect(internal.toAIMap()['projectId'], 'devsync:github_123');
  });
}
