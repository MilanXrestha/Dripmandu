import '../repositories/profile_repository.dart';

class UpdatePassword {
  final ProfileRepository repository;

  UpdatePassword(this.repository);

  Future<void> call({
    required String oldPassword,
    required String newPassword,
  }) async {
    return await repository.updatePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }
}