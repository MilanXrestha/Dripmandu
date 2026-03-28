import '../entities/user.dart';

abstract class AuthRepository {
  Stream<User?> get authStateChanges;

  Future<User> signInWithEmailPassword(String email, String password);

  Future<User> signUpWithEmailPassword(
    String email,
    String password,
    String displayName,
  );

  Future<void> resetPassword(String email);

  Future<User> signInWithGoogle();

  Future<void> signOut();
}
