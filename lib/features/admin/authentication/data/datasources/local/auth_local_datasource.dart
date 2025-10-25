import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/auth_model.dart';

/// Abstract class defining the contract for local authentication data source operations.
abstract class AuthLocalDataSource {
  /// Checks if a user is currently logged in.
  Future<bool> isLoggedIn();

  /// Retrieves the stored user data.
  Future<AuthModel?> getUser();

  /// Saves user data to local storage.
  Future<void> saveUser(AuthModel user);

  /// Clears all user data from local storage.
  Future<void> clearUser();
}

/// Implementation of [AuthLocalDataSource] using [SharedPreferences] and [Hive] for persistent storage.
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;
  final Box<String> authBox;

  /// Key for the Hive box used to store authentication data.
  static const String AUTH_BOX = 'auth_box';

  /// Key for storing user data in Hive.
  static const String USER_KEY = 'user';

  /// Key for storing the authentication token in SharedPreferences.
  static const String TOKEN_KEY = 'auth_token';

  /// Key for storing admin status in SharedPreferences.
  static const String IS_ADMIN_KEY = 'is_admin';

  /// Key for storing user role in SharedPreferences.
  static const String USER_ROLE_KEY = 'user_role';

  /// Constructor requiring initialized [SharedPreferences] and [Hive] box instances.
  AuthLocalDataSourceImpl({
    required this.sharedPreferences,
    required this.authBox,
  });

  /// Factory method to create an instance of [AuthLocalDataSourceImpl].
  /// Initializes [SharedPreferences] and opens a [Hive] box for storage.
  static Future<AuthLocalDataSourceImpl> create() async {
    final prefs = await SharedPreferences.getInstance();
    await Hive.initFlutter();
    final box = await Hive.openBox<String>(AUTH_BOX);

    return AuthLocalDataSourceImpl(sharedPreferences: prefs, authBox: box);
  }

  @override
  Future<bool> isLoggedIn() async {
    /// Retrieves token from [SharedPreferences] and user data from [Hive].
    final spToken = sharedPreferences.getString(TOKEN_KEY);
    final hiveUser = authBox.get(USER_KEY);
    final userRole = sharedPreferences.getString(USER_ROLE_KEY);

    /// Verifies if both token and user data exist, and checks if the user has an admin role.
    if (spToken != null && hiveUser != null) {
      return userRole == 'admin';
    }
    return false;
  }

  @override
  Future<AuthModel?> getUser() async {
    /// Retrieves serialized user data from [Hive].
    final userString = authBox.get(USER_KEY);
    if (userString != null) {
      try {
        /// Deserializes and returns the user data as an [AuthModel].
        return AuthModel.fromJson(json.decode(userString));
      } catch (e) {
        /// Returns null if parsing fails.
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> saveUser(AuthModel user) async {
    /// Serializes and saves user data to [Hive].
    await authBox.put(USER_KEY, json.encode(user.toJson()));

    /// Saves critical user information to [SharedPreferences] for redundancy.
    await sharedPreferences.setString(TOKEN_KEY, user.token ?? '');
    await sharedPreferences.setBool(IS_ADMIN_KEY, user.isAdmin);
    await sharedPreferences.setString(USER_ROLE_KEY, user.userRole ?? 'user');
    await sharedPreferences.setString('user_email', user.email);
  }

  @override
  Future<void> clearUser() async {
    /// Deletes user data from [Hive].
    await authBox.delete(USER_KEY);

    /// Removes authentication-related data from [SharedPreferences].
    await sharedPreferences.remove(TOKEN_KEY);
    await sharedPreferences.remove(IS_ADMIN_KEY);
    await sharedPreferences.remove(USER_ROLE_KEY);
  }
}
