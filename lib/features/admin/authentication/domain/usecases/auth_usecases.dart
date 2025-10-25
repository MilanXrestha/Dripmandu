import '../entities/auth_entity.dart';
import '../repositories/auth_repository.dart';

/// Encapsulates authentication-related use cases, interacting with the [AuthRepository].
class AuthUseCases {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  AuthUseCases(this.repository);

  /// Checks the current authentication status of the user.
  Future<bool> checkAuthStatus() async {
    return await repository.isLoggedIn();
  }

  /// Retrieves the currently logged-in user's data, if available.
  Future<AuthEntity?> getCurrentUser() async {
    return await repository.getCurrentUser();
  }

  /// Performs a login operation with the provided email and password.
  Future<AuthEntity> login(String email, String password) async {
    return await repository.login(email, password);
  }

  /// Logs out the current user, clearing associated data.
  Future<void> logout() async {
    await repository.logout();
  }
}
