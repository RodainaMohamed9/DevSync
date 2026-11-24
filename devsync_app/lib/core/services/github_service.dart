import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

class GithubService {
  static const String _host = 'api.github.com';

  static const Duration _timeout = Duration(seconds: 15);

  static const Map<String, String> _headers = {
    'Accept': 'application/vnd.github+json',
    'User-Agent': 'DevSync-App',
    'X-GitHub-Api-Version': '2022-11-28',
  };

  String _validateUsername(String username) {
    final value = username.trim();

    final pattern = RegExp(r'^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,38})$');

    if (!pattern.hasMatch(value) ||
        value.endsWith('-') ||
        value.contains('--')) {
      throw Exception('Invalid GitHub username.');
    }

    return value;
  }

  Future<http.Response> _get(String path, {Map<String, String>? query}) async {
    try {
      final response = await http
          .get(Uri.https(_host, path, query), headers: _headers)
          .timeout(_timeout);

      if (response.statusCode == 429 ||
          (response.statusCode == 403 &&
              response.headers['x-ratelimit-remaining'] == '0')) {
        throw Exception(
          'GitHub API rate limit reached. Please try again later.',
        );
      }

      return response;
    } on TimeoutException {
      throw Exception('GitHub request timed out.');
    } on http.ClientException {
      throw Exception('Unable to connect to GitHub.');
    }
  }

  Future<Map<String, dynamic>> fetchUserGithubData(String username) async {
    final value = _validateUsername(username);

    final response = await _get(
      '/users/$value/repos',
      query: {
        'sort': 'updated',
        'direction': 'desc',
        'per_page': '10',
        'type': 'owner',
      },
    );

    if (response.statusCode == 404) {
      throw Exception('GitHub user not found.');
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to load GitHub repositories.');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('Invalid GitHub response.');
    }

    final languageCount = <String, int>{};

    final topRepositories = <Map<String, dynamic>>[];

    for (final item in decoded) {
      if (item is! Map<String, dynamic>) continue;

      if (item['archived'] == true || item['disabled'] == true) {
        continue;
      }

      final repoName = item['name']?.toString() ?? '';

      final ownerData = item['owner'];

      if (ownerData is! Map) continue;

      final owner = ownerData['login']?.toString() ?? '';

      if (repoName.isEmpty || owner.isEmpty) continue;

      if (item['fork'] == true) {
        final commitsResponse = await _get(
          '/repos/$owner/$repoName/commits',
          query: {'author': value, 'per_page': '1'},
        );

        if (commitsResponse.statusCode != 200) {
          continue;
        }

        final commits = jsonDecode(commitsResponse.body);

        if (commits is! List || commits.isEmpty) {
          continue;
        }
      }

      final language = item['language']?.toString() ?? '';

      if (language.isNotEmpty) {
        languageCount.update(language, (count) => count + 1, ifAbsent: () => 1);
      }

      if (topRepositories.length < 3) {
        topRepositories.add({
          'name': repoName,
          'description': item['description'] ?? 'No description provided.',
          'language': language.isEmpty ? 'Not specified' : language,
          'url': item['html_url'] ?? '',
          'stars': item['stargazers_count'] ?? 0,
          'forks': item['forks_count'] ?? 0,
          'updatedAt': item['updated_at'],
        });
      }
    }

    final sortedSkills = languageCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'skills': sortedSkills.take(8).map((entry) => entry.key).toList(),
      'repositories': topRepositories,
    };
  }

  Future<bool> checkUserExists(String username) async {
    final value = _validateUsername(username);

    final response = await _get('/users/$value');

    if (response.statusCode == 200) return true;

    if (response.statusCode == 404) return false;

    throw Exception('Unable to validate GitHub username.');
  }
}
