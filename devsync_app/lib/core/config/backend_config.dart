class BackendConfig {
  BackendConfig._();

  static const String _configuredUrl = String.fromEnvironment('BACKEND_URL');
  static const String productionUrl = 'https://devsync-backend-eight.vercel.app';

  static String get baseUrl => _configuredUrl.trim().isEmpty
      ? productionUrl
      : _configuredUrl.trim();
}
