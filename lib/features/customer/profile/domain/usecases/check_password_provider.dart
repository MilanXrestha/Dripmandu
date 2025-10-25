import '../repositories/profile_repository.dart';

class CheckPasswordProvider {
  final ProfileRepository repository;

  CheckPasswordProvider(this.repository);

  Future<bool> call() async {
    return await repository.hasPasswordProvider();
  }
}