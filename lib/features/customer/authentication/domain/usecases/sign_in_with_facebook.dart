import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignInWithFacebook {
  final AuthRepository repository;

  SignInWithFacebook(this.repository);

  Future<User> call() async {
    return await repository.signInWithFacebook();
  }
}