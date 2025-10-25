import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/local/user_local_datasource.dart';
import '../datasources/remote/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;
  final UserLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  UserRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<UserEntity>> getUsers() async {
    if (await networkInfo.isConnected) {
      try {
        final users = await remoteDataSource.getUsers();

        // Cache the data for offline access
        await localDataSource.cacheUsers(users);

        return users;
      } on ServerException catch (e) {
        

        // If server error, try to get cached data
        final cachedUsers = await localDataSource.getCachedUsers();
        if (cachedUsers.isNotEmpty) {
          
          return cachedUsers;
        }
        throw Exception(e.message);
      }
    } else {
      

      // No internet, get cached data
      final cachedUsers = await localDataSource.getCachedUsers();
      if (cachedUsers.isNotEmpty) {
        
        return cachedUsers;
      }
      throw Exception('No internet connection and no cached data available');
    }
  }

  @override
  Future<UserEntity> getUserById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDataSource.getUserById(id);

        // Cache the user
        await localDataSource.cacheUser(user);

        return user;
      } on ServerException catch (e) {
        // Try to find in cached data
        final cachedUser = await localDataSource.getCachedUserById(id);
        if (cachedUser != null) {
          return cachedUser;
        }
        throw Exception(e.message);
      }
    } else {
      // Try to find in cached data
      final cachedUser = await localDataSource.getCachedUserById(id);
      if (cachedUser != null) {
        return cachedUser;
      }
      throw Exception('No internet connection and user not found in cache');
    }
  }

  @override
  Future<UserEntity> updateUserRole(String id, String role) async {
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDataSource.updateUserRole(id, role);

        // Update cache
        await localDataSource.cacheUser(user);

        return user;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<bool> deleteUser(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final success = await remoteDataSource.deleteUser(id);

        // Update cache - get all users and remove the deleted one
        if (success) {
          final users = await localDataSource.getCachedUsers();
          users.removeWhere((user) => user.id == id);
          await localDataSource.cacheUsers(users);
        }

        return success;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<UserEntity> updateProfilePhoto(String userId, String imagePath) async {
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDataSource.updateProfilePhoto(userId, imagePath);

        // Update cache
        await localDataSource.cacheUser(user);

        return user;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<UserEntity> updateUserProfile(String userId, {
    String? fullName,
    String? email,
    String? phone,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDataSource.updateUserProfile(
          userId,
          fullName: fullName,
          email: email,
          phone: phone,
        );

        // Update cache
        await localDataSource.cacheUser(user);

        return user;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<bool> updateUserPassword(String userId, String currentPassword, String newPassword) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.updateUserPassword(
          userId,
          currentPassword,
          newPassword,
        );
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }
}