/// Defines the available build flavors for the application.
///
/// Each flavor represents a distinct build configuration or environment.
enum Flavor {
  /// Development environment.
  dev,

  /// Staging environment used for pre-production testing.
  staging,

  /// Production environment for end users.
  prod,
}

/// A utility class for managing and accessing flavor-specific configuration.
///
/// This class provides convenient access to the current app flavor,
/// along with flavor-dependent values such as the application title.
class F {
  /// The currently active application flavor.
  ///
  /// This must be set during app initialization and cannot be modified afterward.
  static late final Flavor appFlavor;

  /// Returns the name of the current flavor as a string.
  static String get name => appFlavor.name;

  /// Returns the application title based on the current flavor.
  static String get title {
    switch (appFlavor) {
      case Flavor.dev:
        return 'Dripmandu DEV';
      case Flavor.staging:
        return 'Dripmandu STAGING';
      case Flavor.prod:
        return 'Dripmandu';
    }
  }
}
