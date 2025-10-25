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

  Future<User> signInWithFacebook();

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(User) verificationCompleted,
    required Function(Exception) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  });

  Future<User> verifyOTP({required String verificationId, required String otp});

  Future<void> signOut();
}
