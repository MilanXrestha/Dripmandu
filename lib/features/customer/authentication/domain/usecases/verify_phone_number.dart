import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class VerifyPhoneNumber {
  final AuthRepository repository;

  VerifyPhoneNumber(this.repository);

  Future<void> call({
    required String phoneNumber,
    required Function(User) verificationCompleted,
    required Function(Exception) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    return await repository.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: verificationCompleted,
      verificationFailed: verificationFailed,
      codeSent: codeSent,
      codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
    );
  }
}