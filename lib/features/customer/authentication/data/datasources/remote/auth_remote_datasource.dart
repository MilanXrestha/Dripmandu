import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../models/user_model.dart';

abstract class AuthRemoteDataSource {
  firebase_auth.FirebaseAuth get firebaseAuth;

  Stream<UserModel?> get authStateChanges;

  Future<UserModel> signInWithEmailPassword(String email, String password);

  Future<UserModel> signUpWithEmailPassword(
      String email,
      String password,
      String displayName,
      );

  Future<void> resetPassword(String email);

  Future<UserModel> signInWithGoogle();

  Future<UserModel> syncUserWithDatabase(UserModel user, {String? fcmToken});

  Future<void> signOut();

  Future<bool> updateFcmToken(String fcmToken);
  Future<bool> removeFcmToken();
}