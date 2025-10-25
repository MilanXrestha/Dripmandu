import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/constants/app_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import 'profile_remote_datasource.dart';

/// Implementation of profile remote data source
/// Handles image uploads to Cloudinary, Firebase profile updates,
/// backend API synchronization, and password management
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final firebase_auth.FirebaseAuth firebaseAuth;
  final Dio dio;
  late final CloudinaryPublic _cloudinary;

  ProfileRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.dio,
  }) {
    // Initialize Cloudinary client with app credentials
    _cloudinary = CloudinaryPublic(
      AppConstants.cloudinaryCloudName,
      AppConstants.cloudinaryUploadPreset,
      cache: false,
    );
  }

  @override
  Future<String> uploadImageToCloudinary(File imageFile, String userId) async {
    try {
      // Validate file exists
      if (!imageFile.existsSync()) {
        throw ServerException(message: 'Image file does not exist');
      }

      // Validate file is not empty
      if (imageFile.lengthSync() == 0) {
        throw ServerException(message: 'Image file is empty');
      }

      // Generate timestamp to bypass Cloudinary cache and force refresh
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      // Upload to Cloudinary with organized folder structure
      final response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: 'profiles',
          resourceType: CloudinaryResourceType.Image,
          publicId: 'user_${userId}_$timestamp', // Unique ID with timestamp
        ),
      );

      // Append version parameter to force browser cache reload
      final secureUrl = '${response.secureUrl}?v=$timestamp';

      return secureUrl;
    } catch (e) {
      throw ServerException(message: 'Failed to upload image: $e');
    }
  }

  @override
  Future<void> updateFirebaseProfile({
    String? displayName,
    String? photoUrl,
    String? email,
  }) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'User not authenticated');
      }

      // Update display name if provided
      if (displayName != null) {
        await user.updateDisplayName(displayName);
      }

      // Update photo URL if provided
      if (photoUrl != null) {
        await user.updatePhotoURL(photoUrl);
      }

      // Update email with verification if provided and different
      if (email != null && email != user.email) {
        await user.verifyBeforeUpdateEmail(email);
      }

      // Reload user data to reflect changes
      await user.reload();
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Failed to update profile');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updateBackendProfile({
    String? fullName,
    String? phone,
    String? photoUrl,
  }) async {
    try {
      // Update photo separately if provided
      if (photoUrl != null) {
        await _updateProfilePhoto(photoUrl);
      }

      // Update profile data if any fields provided
      if (fullName != null || phone != null) {
        await _updateProfileData(fullName: fullName, phone: phone);
      }
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  /// Updates profile photo via dedicated photo endpoint
  /// Uses PATCH method for photo-specific updates
  Future<void> _updateProfilePhoto(String photoUrl) async {
    try {
      final response = await dio.patch(
        '${ApiConstants.baseUrl}/api/users/photo',
        data: {'photo_url': photoUrl},
      );

      if (response.statusCode != 200) {
        throw ServerException(
          message: 'Failed to update profile photo: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ??
            e.response?.data?['error'] ??
            'Failed to update profile photo',
      );
    }
  }

  /// Updates profile data via dedicated profile endpoint
  /// Uses PUT method for complete profile data updates
  Future<void> _updateProfileData({
    String? fullName,
    String? phone,
  }) async {
    try {
      final data = <String, dynamic>{};

      // Build update payload with provided fields
      if (fullName != null) {
        data['full_name'] = fullName;
      }
      if (phone != null) {
        data['phone'] = phone;
      }

      // Skip request if no data to update
      if (data.isEmpty) {
        return;
      }

      final response = await dio.put(
        '${ApiConstants.baseUrl}/api/users/profile',
        data: data,
      );

      if (response.statusCode != 200) {
        throw ServerException(
          message: 'Failed to update profile data: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ??
            e.response?.data?['error'] ??
            'Failed to update profile data',
      );
    }
  }

  @override
  Future<void> addPasswordCredential(String email, String password) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'User not authenticated');
      }

      // Verify user doesn't already have password
      final hasPassword = await hasPasswordProvider();
      if (hasPassword) {
        throw const AuthException(message: 'Password already exists');
      }

      // Link email/password credential to existing account
      final credential = firebase_auth.EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await user.linkWithCredential(credential);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Failed to add password');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updatePassword({
    required String email,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'User not authenticated');
      }

      // Create credential with old password for re-authentication
      final credential = firebase_auth.EmailAuthProvider.credential(
        email: email,
        password: oldPassword,
      );

      // Re-authenticate user before password change (security requirement)
      await user.reauthenticateWithCredential(credential);

      // Update to new password
      await user.updatePassword(newPassword);
    } on firebase_auth.FirebaseAuthException catch (e) {
      // Provide specific error for wrong password
      if (e.code == 'wrong-password') {
        throw const AuthException(message: 'Old password is incorrect');
      }
      throw AuthException(message: e.message ?? 'Failed to update password');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> hasPasswordProvider() async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) return false;

      // Check if password provider exists in user's linked providers
      final hasPassword = user.providerData
          .any((info) => info.providerId == 'password');

      return hasPassword;
    } catch (e) {
      return false;
    }
  }
}