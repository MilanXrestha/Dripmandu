import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import '../../../../../core/error/exceptions.dart';
import '../../../../../core/error/failures.dart';
import '../../../authentication/data/datasources/local/auth_local_datasource.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../../authentication/domain/entities/user.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/remote/profile_remote_datasource.dart';

/// Repository implementation for profile operations
/// Coordinates between remote data sources (Firebase, Backend API, Cloudinary)
/// and local cache to maintain profile consistency across all systems
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final firebase_auth.FirebaseAuth firebaseAuth;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.firebaseAuth,
  });

  @override
  Future<String> uploadProfilePicture(File imageFile, String userId) async {
    try {
      // Step 1: Upload image to Cloudinary CDN
      // Must complete first to get the image URL for subsequent updates
      final imageUrl = await remoteDataSource.uploadImageToCloudinary(
        imageFile,
        userId,
      );

      // Step 2: Update Firebase Authentication profile
      // Updates the photoURL in Firebase user profile
      await remoteDataSource.updateFirebaseProfile(photoUrl: imageUrl);

      // Step 3: Update backend database
      // Syncs the new photo URL to the application database
      await remoteDataSource.updateBackendProfile(photoUrl: imageUrl);

      // Step 4: Update local cache
      // Ensures UI reflects the new photo immediately without refetch
      final currentUser = await localDataSource.getUser();
      if (currentUser != null) {
        final updatedUser = UserModel(
          id: currentUser.id,
          email: currentUser.email,
          fullName: currentUser.fullName,
          phone: currentUser.phone,
          fcmToken: currentUser.fcmToken,
          userRole: currentUser.userRole,
          photoUrl: imageUrl,
          createdAt: currentUser.createdAt,
          updatedAt: DateTime.now().toIso8601String(),
          addresses: currentUser.addresses,
          firebaseUid: currentUser.firebaseUid,
        );
        await localDataSource.saveUser(updatedUser);
      }

      return imageUrl;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message);
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<User> updateUserProfile({
    required String userId,
    String? fullName,
    String? email,
    String? phone,
    String? photoUrl,
  }) async {
    try {
      // Step 1: Update Firebase Authentication profile
      // Syncs display name, email, and photo URL with Firebase
      await remoteDataSource.updateFirebaseProfile(
        displayName: fullName,
        email: email,
        photoUrl: photoUrl,
      );

      // Step 2: Update backend database
      // Persists profile changes to application database
      await remoteDataSource.updateBackendProfile(
        fullName: fullName,
        phone: phone,
        photoUrl: photoUrl,
      );

      // Step 3: Retrieve current user from cache
      final currentUser = await localDataSource.getUser();
      if (currentUser == null) {
        throw const AuthException(message: 'User not found in cache');
      }

      // Step 4: Create updated user model with merged data
      // Preserves unchanged fields while updating modified ones
      final updatedUser = UserModel(
        id: currentUser.id,
        email: email ?? currentUser.email,
        fullName: fullName ?? currentUser.fullName,
        phone: phone ?? currentUser.phone,
        fcmToken: currentUser.fcmToken,
        userRole: currentUser.userRole,
        photoUrl: photoUrl ?? currentUser.photoUrl,
        createdAt: currentUser.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
        addresses: currentUser.addresses,
        firebaseUid: currentUser.firebaseUid,
      );

      // Step 5: Save updated user to local cache
      // Ensures immediate UI update without network fetch
      await localDataSource.saveUser(updatedUser);

      return updatedUser;
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> addPassword(String newPassword) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'User not authenticated');
      }

      // Retrieve user's email for password credential
      final email = user.email;
      if (email == null) {
        throw const AuthException(message: 'Email not found');
      }

      // Link password credential to account
      // Used for social login users adding password authentication
      await remoteDataSource.addPasswordCredential(email, newPassword);
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> updatePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'User not authenticated');
      }

      // Retrieve user's email for re-authentication
      final email = user.email;
      if (email == null) {
        throw const AuthException(message: 'Email not found');
      }

      // Update password after re-authentication verification
      await remoteDataSource.updatePassword(
        email: email,
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<bool> hasPasswordProvider() async {
    try {
      return await remoteDataSource.hasPasswordProvider();
    } catch (e) {
      return false;
    }
  }
}
