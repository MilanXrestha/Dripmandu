import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignUpWithEmailPassword {
  final AuthRepository repository;

  SignUpWithEmailPassword(this.repository);

  Future<User> call(String email, String password, String displayName) async {
    return await repository.signUpWithEmailPassword(
      email,
      password,
      displayName,
    );
  }
}