import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/auth_local_datasource.dart';
import '../datasources/remote/auth_remote_datasource.dart';

/// Implementation of [AuthRepository] handling authentication operations.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  /// Constructor requiring dependencies for remote and local data sources, and network information.
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<bool> isLoggedIn() async {
    /// Checks if a user is logged in by querying the local data source.
    return await localDataSource.isLoggedIn();
  }

  @override
  Future<AuthEntity?> getCurrentUser() async {
    /// Retrieves the currently stored user from the local data source.
    return await localDataSource.getUser();
  }

  @override
  Future<AuthEntity> login(String email, String password) async {
    /// Verifies network connectivity before attempting login.
    if (await networkInfo.isConnected) {
      try {
        /// Performs login via the remote data source and saves user data locally.
        final user = await remoteDataSource.login(email, password);
        await localDataSource.saveUser(user);
        return user;
      } on ServerException catch (e) {
        /// Propagates server-related errors with a message.
        throw Exception(e.message);
      }
    } else {
      /// Throws an exception if no internet connection is available.
      throw Exception('No internet connection');
    }
  }

  @override
  Future<void> logout() async {
    /// Clears user data from local storage to log out the user.
    await localDataSource.clearUser();
  }
}
