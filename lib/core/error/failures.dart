import 'package:equatable/equatable.dart';

/// Base class for representing different types of failures in the application,
/// extending Equatable for value comparison.
abstract class Failure extends Equatable {
  /// The error message associated with the failure.
  final String message;

  const Failure({required this.message});

  /// Properties used for equality comparison.
  @override
  List<Object> get props => [message];
}

/// Represents a failure due to server-related issues.
class ServerFailure extends Failure {
  const ServerFailure({required super.message});
}

/// Represents a failure due to network connectivity issues.
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message});
}

/// Represents a failure during authentication processes.
class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

/// Represents a failure during cache-related operations.
class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}