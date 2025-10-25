import 'package:hive/hive.dart';
import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../../../../core/utils/proto_serializer.dart';
import '../../models/user_model.dart';
import '../../models/address_model.dart';
import '../../../../../../../generated/protos/user.pb.dart';

abstract class UserLocalDataSource {
  Future<List<UserModel>> getCachedUsers();
  Future<UserModel?> getCachedUserById(String id);
  Future<void> cacheUsers(List<UserModel> users);
  Future<void> cacheUser(UserModel user);
  Future<void> clearCachedUsers();
  bool hasCachedData();
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  @override
  Future<List<UserModel>> getCachedUsers() async {
    try {
      

      if (!hasCachedData()) {
        
        return [];
      }

      // Get users from Hive as plain JSON
      final users = await HiveManager.getEntities<UserModel>(
        HiveManager.usersBoxName,
            (json) => UserModel.fromJson(json),
      );

      
      return users;
    } catch (e) {
      
      return [];
    }
  }

  @override
  Future<UserModel?> getCachedUserById(String id) async {
    try {
      

      // Get all users from cache
      final users = await getCachedUsers();

      // Find user with matching ID
      final user = users.where((user) => user.id == id).firstOrNull;
      if (user != null) {
        
      } else {
        
      }

      return user;
    } catch (e) {
      
      return null;
    }
  }

  @override
  Future<void> cacheUsers(List<UserModel> users) async {
    try {
      

      // Save users to Hive
      await HiveManager.saveEntities(
        HiveManager.usersBoxName,
        users,
            (user) => user.toJson(),
      );

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      

      // Get current cached users
      final currentUsers = await getCachedUsers();

      // Replace user if exists, otherwise add
      bool found = false;
      for (int i = 0; i < currentUsers.length; i++) {
        if (currentUsers[i].id == user.id) {
          currentUsers[i] = user;
          found = true;
          break;
        }
      }

      if (!found) {
        currentUsers.add(user);
      }

      // Cache updated list
      await cacheUsers(currentUsers);

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<void> clearCachedUsers() async {
    try {
      await HiveManager.clearBox(HiveManager.usersBoxName);
      
    } catch (e) {
      
    }
  }

  @override
  bool hasCachedData() {
    return HiveManager.hasData(HiveManager.usersBoxName) &&
        HiveManager.isDataValid(HiveManager.usersBoxName);
  }
}