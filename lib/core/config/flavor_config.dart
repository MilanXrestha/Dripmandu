/// Defines the available build flavors for the application.
enum Flavor {
  dev,
  staging,
  prod,
}

/// Manages configuration settings for different build flavors of the application.
class FlavorConfig {
  /// The selected build flavor (dev, staging, or prod).
  final Flavor flavor;

  /// The name of the application for the current flavor.
  final String name;

  /// The base URL for API requests in the current flavor.
  final String apiBaseUrl;

  /// Whether logging is enabled for the current flavor.
  final bool enableLogging;

  /// Whether analytics is enabled for the current flavor.
  final bool enableAnalytics;

  FlavorConfig({
    required this.flavor,
    required this.name,
    required this.apiBaseUrl,
    required this.enableLogging,
    required this.enableAnalytics,
  });

  /// Singleton instance of FlavorConfig.
  static FlavorConfig? _instance;

  /// Retrieves the singleton instance of FlavorConfig, throwing an exception if not initialized.
  static FlavorConfig get instance {
    if (_instance == null) {
      throw Exception('FlavorConfig not initialized. Call initialize() first.');
    }
    return _instance!;
  }

  /// Initializes the FlavorConfig singleton with the specified configuration.
  static void initialize({
    required Flavor flavor,
    required String name,
    required String apiBaseUrl,
    bool enableLogging = true,
    bool enableAnalytics = true,
  }) {
    _instance = FlavorConfig(
      flavor: flavor,
      name: name,
      apiBaseUrl: apiBaseUrl,
      enableLogging: enableLogging,
      enableAnalytics: enableAnalytics,
    );
  }

  /// Checks if the current flavor is development.
  bool get isDevelopment => flavor == Flavor.dev;

  /// Checks if the current flavor is staging.
  bool get isStaging => flavor == Flavor.staging;

  /// Checks if the current flavor is production.
  bool get isProduction => flavor == Flavor.prod;

  /// Constructs a full API URL by appending the endpoint to the base URL.
  /// Ensures no double slashes by normalizing the endpoint.
  String getApiUrl(String endpoint) {
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    return '$apiBaseUrl$cleanEndpoint';
  }

  @override
  String toString() {
    return 'FlavorConfig(flavor: $flavor, name: $name, apiBaseUrl: $apiBaseUrl)';
  }
}