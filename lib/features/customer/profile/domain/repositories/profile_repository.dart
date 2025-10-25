import 'dart:io';
import '../../../authentication/domain/entities/user.dart';

abstract class ProfileRepository {
  /// Upload profile picture and return the URL
  Future<String> uploadProfilePicture(File imageFile, String userId);

  /// Update user profile information
  Future<User> updateUserProfile({
    required String userId,
    String? fullName,
    String? email,
    String? phone,
    String? photoUrl,
  });

  /// Add password for social login users
  Future<void> addPassword(String newPassword);

  /// Update existing password
  Future<void> updatePassword({
    required String oldPassword,
    required String newPassword,
  });

  /// Check if user has password provider
  Future<bool> hasPasswordProvider();
}