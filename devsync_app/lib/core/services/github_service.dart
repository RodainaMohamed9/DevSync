import 'dart:convert';
import 'package:http/http.dart' as http;

class GithubService {
  static const String _baseUrl = 'https://api.github.com';

  Future<Map<String, dynamic>> fetchUserGithubData(String username) async {
    try {
      final reposResponse = await http.get(
        Uri.parse('$_baseUrl/users/$username/repos?sort=updated&per_page=10'),
        headers: {
          'Accept': 'application/vnd.github.v3+json',
          'User-Agent': 'DevSync-App',
        },
      );

      if (reposResponse.statusCode == 404) {
        throw Exception('GitHub user not found');
      } else if (reposResponse.statusCode != 200) {
        throw Exception('Failed to load GitHub data');
      }

      List<dynamic> repos = jsonDecode(reposResponse.body);
      Map<String, int> languageCount = {};
      List<Map<String, dynamic>> topRepositories = [];

      for (var repo in repos) {
        final repoName = repo['name'];
        final owner = repo['owner']['login'];

        // 1. Check if it's a fork. If yes, verify user's commits.
        if (repo['fork'] == true) {
          final commitsResponse = await http.get(
            Uri.parse('$_baseUrl/repos/$owner/$repoName/commits?author=$username&per_page=1'),
            headers: {'Accept': 'application/vnd.github.v3+json', 'User-Agent': 'DevSync-App'},
          );

          if (commitsResponse.statusCode == 200) {
            List<dynamic> commits = jsonDecode(commitsResponse.body);
            if (commits.isEmpty) continue; // Skip if no commits by this user
          } else {
            continue;
          }
        }

        // 2. Fetch the detailed languages for this valid repo
        final langsResponse = await http.get(
          Uri.parse('$_baseUrl/repos/$owner/$repoName/languages'),
          headers: {'Accept': 'application/vnd.github.v3+json', 'User-Agent': 'DevSync-App'},
        );

        String primaryLanguageForUI = repo['language'] ?? 'Mixed'; // Default to Mixed instead of Other

        if (langsResponse.statusCode == 200) {
          Map<String, dynamic> langsData = jsonDecode(langsResponse.body);
          
          if (langsData.isNotEmpty) {
            // Get the language with the highest bytes for the UI card
            var sortedLangs = langsData.entries.toList()..sort((a, b) => (b.value as int).compareTo(a.value as int));
            primaryLanguageForUI = sortedLangs.first.key;
          }

          // Aggregate all languages into the user's skills profile
          langsData.forEach((lang, bytes) {
            // We skip HTML and CSS here so they don't dominate the skills list
            if (lang != 'HTML' && lang != 'CSS') {
              languageCount[lang] = (languageCount[lang] ?? 0) + (bytes as int);
            }
          });
        }

        // 3. Add to top 3 repositories for the UI
        if (topRepositories.length < 3) {
          topRepositories.add({
            'name': repoName,
            'description': repo['description'] ?? 'No description provided.',
            'language': primaryLanguageForUI,
          });
        }
      }

      // 4. Sort and extract top 8 skills
      var sortedSkills = languageCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      
      List<String> topSkills = sortedSkills.take(8).map((e) => e.key).toList();

      return {
        'skills': topSkills,
        'repositories': topRepositories,
      };
      
    } catch (e) {
      throw Exception(e.toString());
    }
  }

    // Check if a GitHub user exists
  Future<bool> checkUserExists(String username) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$username'),
        headers: {'User-Agent': 'DevSync-App'},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}