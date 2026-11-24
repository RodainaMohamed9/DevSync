import 'package:flutter/foundation.dart';

class BackendConfig {
  BackendConfig._();

  static const String _configuredUrl =
      String.fromEnvironment('BACKEND_URL');

  static String get baseUrl {
    if (_configuredUrl.isNotEmpty) {
      return _configuredUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:3000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }

    return 'http://localhost:3000';
  }
}