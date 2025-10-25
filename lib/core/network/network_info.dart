import 'package:internet_connection_checker/internet_connection_checker.dart';

/// Defines the interface for checking network connectivity status.
abstract class NetworkInfo {
  /// Returns whether the device has an active network connection.
  Future<bool> get isConnected;
}

/// Implementation of [NetworkInfo] using the InternetConnectionChecker package.
class NetworkInfoImpl implements NetworkInfo {
  /// The connection checker used to verify network status.
  final InternetConnectionChecker connectionChecker;

  NetworkInfoImpl(this.connectionChecker);

  /// Retrieves the current network connection status.
  @override
  Future<bool> get isConnected => connectionChecker.hasConnection;
}
