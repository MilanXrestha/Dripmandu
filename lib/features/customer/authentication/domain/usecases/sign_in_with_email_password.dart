import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmailPassword {
  final AuthRepository repository;

  SignInWithEmailPassword(this.repository);

  Future<User> call(String email, String password) async {
    return await repository.signInWithEmailPassword(email, password);
  }
}