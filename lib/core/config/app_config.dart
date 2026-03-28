/// Manages configuration settings for the application.
class AppConfig {
  /// The name of the application.
  final String name;

  /// The base URL for API requests.
  final String apiBaseUrl;

  /// Whether logging is enabled.
  final bool enableLogging;

  /// Whether analytics is enabled.
  final bool enableAnalytics;

  AppConfig({
    required this.name,
    required this.apiBaseUrl,
    required this.enableLogging,
    required this.enableAnalytics,
  });

  /// Singleton instance of AppConfig.
  static AppConfig? _instance;

  /// Retrieves the singleton instance of AppConfig, throwing an exception if not initialized.
  static AppConfig get instance {
    if (_instance == null) {
      throw Exception('AppConfig not initialized. Call initialize() first.');
    }
    return _instance!;
  }

  /// Initializes the AppConfig singleton with the specified configuration.
  static void initialize({
    required String name,
    required String apiBaseUrl,
    bool enableLogging = true,
    bool enableAnalytics = true,
  }) {
    _instance = AppConfig(
      name: name,
      apiBaseUrl: apiBaseUrl,
      enableLogging: enableLogging,
      enableAnalytics: enableAnalytics,
    );
  }

  /// Constructs a full API URL by appending the endpoint to the base URL.
  /// Ensures no double slashes by normalizing the endpoint.
  String getApiUrl(String endpoint) {
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    return '$apiBaseUrl$cleanEndpoint';
  }

  @override
  String toString() {
    return 'AppConfig(name: $name, apiBaseUrl: $apiBaseUrl)';
  }
}
