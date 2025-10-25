import '../config/flavor_config.dart';

/// Provides constant values and configuration settings for the application.
class AppConstants {
  /// Retrieves the application name based on the current flavor configuration.
  static String get appName => FlavorConfig.instance.name;

  /// Retrieves the application identifier based on the current flavor.
  static String get appIdentifier {
    switch (FlavorConfig.instance.flavor) {
      case Flavor.dev:
        return 'com.quickcart.dev';
      case Flavor.staging:
        return 'com.quickcart.staging';
      case Flavor.prod:
        return 'com.quickcart';
    }
  }

  /// Network timeout durations (in seconds).
  static const int apiTimeoutDuration = 30;
  static const int connectTimeoutDuration = 30;
  static const int receiveTimeoutDuration = 30;

  /// SharedPreferences keys for storing user and application data.
  static const String prefsUserKey = 'PREFS_USER_KEY';
  static const String prefsAuthTokenKey = 'auth_token';
  static const String prefsLanguageCodeKey = 'PREFS_LANGUAGE_CODE_KEY';
  static const String prefsIsAdminKey = 'is_admin';
  static const String prefsAdminEmailKey = 'admin_email';
  static const String prefsAdminLoggedInKey = 'admin_logged_in';
  static const String prefsUserRoleKey = 'user_role';
  static const String prefsUserIdKey = 'user_id';
  static const String prefsBackendUserIdKey = 'backend_user_id';
  static const String prefsFcmTokenKey = 'fcm_token';

  /// Default application values.
  static const String defaultLanguageCode = 'en';

  /// Pagination settings.
  static const int defaultPageSize = 20;
  static const int defaultPage = 0;

  /// Data synchronization settings.
  static const int syncIntervalMinutes = 15;
  static const int maxRetries = 3;

  /// Cloudinary configuration for image uploads.
  static const String cloudinaryCloudName = 'dyd2hisvo';
  static const String cloudinaryUploadPreset = 'Ecommerce';

  /// Cache duration settings for various data types (in hours).
  static const int productsCacheDuration = 1;
  static const int categoriesCacheDuration = 24;
  static const int bannersCacheDuration = 6;
  static const int reviewsCacheDuration = 1;

  /// Retrieves logging enablement status from the current flavor configuration.
  static bool get enableLogging => FlavorConfig.instance.enableLogging;

  /// Retrieves analytics enablement status from the current flavor configuration.
  static bool get enableAnalytics => FlavorConfig.instance.enableAnalytics;
}