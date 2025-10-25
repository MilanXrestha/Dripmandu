import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class VerifyOTP {
  final AuthRepository repository;

  VerifyOTP(this.repository);

  Future<User> call({
    required String verificationId,
    required String otp,
  }) async {
    return await repository.verifyOTP(
      verificationId: verificationId,
      otp: otp,
    );
  }
}