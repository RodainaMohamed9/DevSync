import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class OwnedRepository {
  final String name, description, language, url;
  final bool isPrivate;
  const OwnedRepository({
    required this.name,
    required this.description,
    required this.language,
    required this.url,
    required this.isPrivate,
  });
  static OwnedRepository? parse(dynamic raw) {
    if (raw is! Map ||
        raw['private'] is! bool ||
        raw['name'] is! String ||
        raw['html_url'] is! String) {
      return null;
    }
    final uri = Uri.tryParse(raw['html_url'] as String);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'github.com' ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.pathSegments.length != 2 ||
        !uri.pathSegments.every(
          (s) =>
              RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(s) && s != '.' && s != '..',
        )) {
      return null;
    }
    return OwnedRepository(
      name: raw['name'] as String,
      description: raw['description'] is String
          ? raw['description'] as String
          : '',
      language: raw['language'] is String ? raw['language'] as String : '',
      url: uri.toString(),
      isPrivate: raw['private'] as bool,
    );
  }
}

class RepositoryPage {
  final List<OwnedRepository> items;
  final bool hasNext;
  const RepositoryPage(this.items, this.hasNext);
}

class OwnedRepositoriesService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  String? _token;
  bool _disposed = false;
  void dispose() {
    _disposed = true;
    clear();
  }

  bool get authorized => _token != null;
  void clear() => _token = null;
  void _check() {
    if (_disposed ||
        _uid == null ||
        _auth.currentUser?.uid != _uid ||
        _auth.currentUser?.emailVerified != true) {
      clear();
      throw StateError('Verified session required.');
    }
  }

  Future<void> authorizePrivate() async {
    _check();
    clear();
    final user = _auth.currentUser!;
    if (!user.providerData.any((p) => p.providerId == 'github.com')) {
      throw StateError(
        'Link GitHub in Profile before authorizing repositories.',
      );
    }
    final provider = GithubAuthProvider()..addScope('repo');
    final result = kIsWeb
        ? await user.reauthenticateWithPopup(provider)
        : await user.reauthenticateWithProvider(provider);
    _check();
    if (result.user?.uid != _uid) throw StateError('Account mismatch.');
    final credential = result.credential;
    final token = credential is OAuthCredential ? credential.accessToken : null;
    if (token == null || token.isEmpty) {
      throw StateError('GitHub did not return repository authorization.');
    }
    _token = token;
  }

  Future<RepositoryPage> page(String username, int page) async {
    _check();
    final token = _token;
    final authenticated = token != null;
    final name = username.trim();
    if (!authenticated &&
        !RegExp(r'^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,38})$').hasMatch(name)) {
      throw StateError('Add your GitHub username in Profile first.');
    }
    final url = Uri.https(
      'api.github.com',
      authenticated ? '/user/repos' : '/users/$name/repos',
      {
        'sort': 'updated',
        'direction': 'desc',
        'per_page': '100',
        'page': '$page',
        if (authenticated) 'affiliation': 'owner' else 'type': 'owner',
      },
    );
    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/vnd.github+json',
            'X-GitHub-Api-Version': '2022-11-28',
            if (authenticated) 'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 20));
    _check();
    if (response.statusCode != 200) {
      if (response.statusCode == 401) clear();
      throw StateError(
        'GitHub repository access failed (${response.statusCode}).',
      );
    }
    final data = jsonDecode(response.body);
    if (data is! List) throw StateError('Invalid repository response.');
    final items = data
        .map(OwnedRepository.parse)
        .whereType<OwnedRepository>()
        .where((r) => authenticated || !r.isPrivate)
        .toList();
    return RepositoryPage(
      items,
      (response.headers['link'] ?? '').contains('rel="next"') ||
          data.length == 100,
    );
  }
}
