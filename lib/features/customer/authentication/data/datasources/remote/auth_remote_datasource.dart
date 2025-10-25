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

  Future<UserModel> signInWithFacebook();

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(UserModel) verificationCompleted,
    required Function(Exception) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  });

  Future<UserModel> verifyOTP({
    required String verificationId,
    required String otp,
  });

  Future<UserModel> syncUserWithDatabase(UserModel user, {String? fcmToken});

  Future<void> signOut();

  // FCM Token Management - CORRECTED SIGNATURES
  Future<bool> updateFcmToken(String fcmToken);
  Future<bool> removeFcmToken();
}