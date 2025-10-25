import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

abstract class ProfileRemoteDataSource {
  /// Upload image to Cloudinary
  Future<String> uploadImageToCloudinary(File imageFile, String userId);

  /// Update Firebase user profile
  Future<void> updateFirebaseProfile({
    String? displayName,
    String? photoUrl,
    String? email,
  });

  /// Update backend profile
  Future<void> updateBackendProfile({
    String? fullName,
    String? phone,
    String? photoUrl,
  });

  /// Add password credential
  Future<void> addPasswordCredential(String email, String password);

  /// Update password
  Future<void> updatePassword({
    required String email,
    required String oldPassword,
    required String newPassword,
  });

  /// Check if user has password provider
  Future<bool> hasPasswordProvider();
}