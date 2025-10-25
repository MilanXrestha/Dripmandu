import '../repositories/auth_repository.dart';

class SignOut {
  final AuthRepository repository;

  SignOut(this.repository);

  // WAIT for sign out to complete (don't fire-and-forget)
  Future<void> call() async {
    await repository.signOut();
  }
}