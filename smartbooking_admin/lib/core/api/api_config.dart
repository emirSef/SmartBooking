class ApiConfig {
  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  static void ensureConfigured() {
    if (baseUrl.isEmpty) {
      throw StateError(
        'API_BASE_URL is not configured. '
        'Run with --dart-define=API_BASE_URL=http://localhost:5017',
      );
    }
  }
}
