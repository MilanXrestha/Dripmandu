/// Represents an exception that occurs during server-related operations.
class ServerException implements Exception {
  /// The error message associated with the server exception.
  final String message;

  const ServerException({required this.message});
}

/// Represents an exception that occurs due to network connectivity issues.
class NetworkException implements Exception {
  /// The error message associated with the network exception.
  final String message;

  const NetworkException({required this.message});
}

/// Represents an exception that occurs during authentication processes.
class AuthException implements Exception {
  /// The error message associated with the authentication exception.
  final String message;

  const AuthException({required this.message});
}

/// Represents an exception that occurs during cache-related operations.
class CacheException implements Exception {
  /// The error message associated with the cache exception.
  final String message;

  const CacheException({required this.message});
}
