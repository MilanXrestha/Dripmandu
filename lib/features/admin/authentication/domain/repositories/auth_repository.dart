import '../entities/auth_entity.dart';

/// Abstract class defining the contract for authentication repository operations.
abstract class AuthRepository {
  /// Checks if a user is currently logged in.
  Future<bool> isLoggedIn();

  /// Retrieves the currently logged-in user's data, if available.
  Future<AuthEntity?> getCurrentUser();

  /// Performs a login operation using the provided email and password.
  Future<AuthEntity> login(String email, String password);

  /// Logs out the current user, clearing associated data.
  Future<void> logout();
}
