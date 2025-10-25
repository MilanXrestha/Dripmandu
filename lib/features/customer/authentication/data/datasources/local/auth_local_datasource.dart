import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../../core/constants/app_constants.dart';
import '../../models/user_model.dart';

abstract class AuthLocalDataSource {
  // New explicit names
  Future<UserModel?> getCachedUser();

  Future<void> cacheUser(UserModel user);

  // Backward-compatibility aliases
  Future<UserModel?> getUser();

  Future<void> saveUser(UserModel user);

  Future<void> clearUser();

  Future<void> clearCache();

  Future<String?> getToken();

  Future<void> cacheToken(String token);

  // FCM token methods
  Future<void> cacheFcmToken(String fcmToken);

  Future<String?> getFcmToken();

  Future<void> clearFcmToken();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;

  AuthLocalDataSourceImpl({required this.sharedPreferences});

  static const String _userKey = AppConstants.prefsUserKey;
  static const String _tokenKey = AppConstants.prefsAuthTokenKey;
  static const String _fcmTokenKey = 'fcm_token';

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final userJsonString = sharedPreferences.getString(_userKey);
      if (userJsonString == null || userJsonString.isEmpty) return null;

      final Map<String, dynamic> jsonMap =
          jsonDecode(userJsonString) as Map<String, dynamic>;
      return UserModel.fromJson(jsonMap);
    } catch (e) {
      // Clear bad cache if it was previously saved using toString()

      await sharedPreferences.remove(_userKey);
      return null;
    }
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      final jsonString = jsonEncode(user.toJson());
      await sharedPreferences.setString(_userKey, jsonString);
    } catch (e) {}
  }

  // Backward-compatibility aliases
  @override
  Future<UserModel?> getUser() => getCachedUser();

  @override
  Future<void> saveUser(UserModel user) => cacheUser(user);

  @override
  Future<void> clearUser() => clearCache();

  @override
  Future<String?> getToken() async => sharedPreferences.getString(_tokenKey);

  @override
  Future<void> cacheToken(String token) async =>
      sharedPreferences.setString(_tokenKey, token);

  @override
  Future<void> clearCache() async {
    await sharedPreferences.remove(_userKey);
    await sharedPreferences.remove(_tokenKey);
    await clearFcmToken();
  }

  @override
  Future<void> cacheFcmToken(String fcmToken) async {
    try {
      await sharedPreferences.setString(_fcmTokenKey, fcmToken);
      final preview = fcmToken.substring(
        0,
        fcmToken.length.clamp(0, 20) as int,
      );
    } catch (e) {}
  }

  @override
  Future<String?> getFcmToken() async {
    try {
      final token = sharedPreferences.getString(_fcmTokenKey);
      if (token != null) {
        final preview = token.substring(0, token.length.clamp(0, 20) as int);
      }
      return token;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> clearFcmToken() async {
    try {
      await sharedPreferences.remove(_fcmTokenKey);
    } catch (e) {}
  }
}
