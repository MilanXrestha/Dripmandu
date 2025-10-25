import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<List<UserEntity>> getUsers();

  Future<UserEntity> getUserById(String id);

  Future<UserEntity> updateUserRole(String id, String role);

  Future<bool> deleteUser(String id);

  Future<UserEntity> updateProfilePhoto(String userId, String imagePath);

  // New methods for profile settings
  Future<UserEntity> updateUserProfile(String userId, {
    String? fullName,
    String? email,
    String? phone,
  });

  Future<bool> updateUserPassword(String userId, String currentPassword, String newPassword);
}