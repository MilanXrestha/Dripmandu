import 'dart:async';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class GetAuthState {
  final AuthRepository repository;

  GetAuthState(this.repository);

  Stream<User?> call() {
    return repository.authStateChanges;
  }
}