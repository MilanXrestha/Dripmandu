import '../repositories/profile_repository.dart';

class AddPassword {
  final ProfileRepository repository;

  AddPassword(this.repository);

  Future<void> call(String newPassword) async {
    return await repository.addPassword(newPassword);
  }
}