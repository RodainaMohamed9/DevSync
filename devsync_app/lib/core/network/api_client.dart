import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../config/backend_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  static const Duration _timeout = Duration(seconds: 45);

  Future<Map<String, dynamic>> post(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw const ApiException('Authentication required.');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw const ApiException('Unable to authenticate.');
    }

    if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
      throw const ApiException('Authentication session changed.');
    }

    final baseUrl = BackendConfig.baseUrl.replaceFirst(RegExp(r'/+$'), '');

    final endpoint = path.startsWith('/') ? path : '/$path';

    late http.Response response;

    try {
      response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        'Server response timed out. Refresh before retrying.',
      );
    } on http.ClientException {
      throw const ApiException('Unable to connect to the server.');
    }

    if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
      throw const ApiException('Authentication session changed.');
    }

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw ApiException(
        'Invalid server response.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 429) {
      final raw = decoded is Map ? decoded['retryAfter'] : null;
      final seconds = raw is int && raw > 0
          ? raw
          : int.tryParse(response.headers['retry-after'] ?? '');
      throw ApiException(
        seconds != null && seconds > 0
            ? 'Request limit reached. Try again in $seconds seconds.'
            : 'Too many requests. Please try again shortly.',
        statusCode: 429,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        decoded is Map
            ? (decoded['error'] ?? decoded['message'] ?? 'Request failed.')
                  .toString()
            : 'Request failed.',
        statusCode: response.statusCode,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Unexpected response format.');
    }

    return decoded;
  }
}
