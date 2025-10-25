import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class UserUseCases {
  final UserRepository repository;

  UserUseCases(this.repository);

  Future<List<UserEntity>> getUsers() async {
    return await repository.getUsers();
  }

  Future<UserEntity> getUserById(String id) async {
    return await repository.getUserById(id);
  }

  Future<UserEntity> updateUserRole(String id, String role) async {
    return await repository.updateUserRole(id, role);
  }

  Future<bool> deleteUser(String id) async {
    return await repository.deleteUser(id);
  }

  Future<UserEntity> updateProfilePhoto(String userId, String imagePath) async {
    return await repository.updateProfilePhoto(userId, imagePath);
  }

  // New use cases for profile settings
  Future<UserEntity> updateUserProfile(String userId, {
    String? fullName,
    String? email,
    String? phone,
  }) async {
    return await repository.updateUserProfile(
      userId,
      fullName: fullName,
      email: email,
      phone: phone,
    );
  }

  Future<bool> updateUserPassword(String userId, String currentPassword, String newPassword) async {
    return await repository.updateUserPassword(userId, currentPassword, newPassword);
  }
}