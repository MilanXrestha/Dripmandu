import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../error/exceptions.dart';
import '../services/fcm_service.dart';

/// Manages authentication tokens and user ID storage for backend synchronization.
class TokenManager {
  static const String _backendUserIdKey = 'backend_user_id';

  /// Retrieves the stored backend authentication token.
  static Future<String?> getBackendToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefsAuthTokenKey);
  }

  /// Saves the backend authentication token to SharedPreferences.
  static Future<void> saveBackendToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefsAuthTokenKey, token);
  }

  /// Clears the stored backend token and user ID from SharedPreferences.
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefsAuthTokenKey);
    await prefs.remove(_backendUserIdKey);
  }

  /// Retrieves the stored backend user ID.
  static Future<String?> getBackendUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_backendUserIdKey);
    } catch (e) {
      return null;
    }
  }

  /// Saves the backend user ID to SharedPreferences.
  static Future<void> saveBackendUserId(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_backendUserIdKey, userId);
    } catch (e) {
      // Handle error silently
    }
  }

  /// Synchronizes the Firebase user with the backend, retrieving and storing the token and user ID.
  /// If [forceRefresh] is true, it bypasses the cached token check.
  static Future<String?> syncUserWithBackend({
    bool forceRefresh = false,
  }) async {
    try {
      if (!forceRefresh) {
        final existingToken = await getBackendToken();
        if (existingToken != null && existingToken.isNotEmpty) {
          return existingToken;
        }
      }

      final firebaseUser = firebase_auth.FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        return null;
      }

      String? fcmToken;
      try {
        fcmToken = await FCMService.instance.getToken();
      } catch (e) {
        // Handle FCM token retrieval failure silently
      }

      final dio = Dio();
      final response = await dio.post(
        '${ApiConstants.baseUrl}/api/users/sync-firebase',
        data: {
          'firebase_uid': firebaseUser.uid,
          'email': firebaseUser.email ?? '',
          'full_name': firebaseUser.displayName ?? '',
          'phone': firebaseUser.phoneNumber ?? '',
          'photo_url': firebaseUser.photoURL ?? '',
          'fcm_token': fcmToken ?? '',
        },
        options: Options(
          headers: {'Content-Type': 'application/json'},
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final userId =
            response.data['user_id']?.toString() ??
            response.data['userId']?.toString() ??
            response.data['user']?['id']?.toString();

        if (userId != null) {
          await saveBackendUserId(userId);
        }

        if (response.data['token'] != null) {
          final backendToken = response.data['token'];
          await saveBackendToken(backendToken);
          return backendToken;
        }

        // Fallback to login endpoint if no token is returned
        final firebaseIdToken = await firebaseUser.getIdToken();
        if (firebaseIdToken == null) {
          throw AuthException(message: 'Failed to get Firebase ID token');
        }

        final loginResponse = await dio.post(
          '${ApiConstants.baseUrl}/api/users/login',
          data: {
            'email': firebaseUser.email,
            'firebase_token': firebaseIdToken,
            'firebase_uid': firebaseUser.uid,
          },
          options: Options(headers: {'Content-Type': 'application/json'}),
        );

        if (loginResponse.statusCode == 200 &&
            loginResponse.data['token'] != null) {
          final backendToken = loginResponse.data['token'];
          await saveBackendToken(backendToken);

          final loginUserId =
              loginResponse.data['user_id']?.toString() ??
              loginResponse.data['userId']?.toString() ??
              loginResponse.data['user']?['id']?.toString();

          if (loginUserId != null) {
            await saveBackendUserId(loginUserId);
          }

          return backendToken;
        } else {
          throw AuthException(
            message: 'Failed to get backend token after sync',
          );
        }
      } else {
        throw ServerException(
          message:
              response.data?['message'] ?? 'Failed to sync user with backend',
        );
      }
    } on DioException catch (e) {
      return null;
    } catch (e) {
      return null;
    }
  }
}
