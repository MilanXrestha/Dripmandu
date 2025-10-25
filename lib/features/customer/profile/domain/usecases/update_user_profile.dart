import '../../../authentication/domain/entities/user.dart';
import '../repositories/profile_repository.dart';

class UpdateUserProfile {
  final ProfileRepository repository;

  UpdateUserProfile(this.repository);

  Future<User> call({
    required String userId,
    String? fullName,
    String? email,
    String? phone,
    String? photoUrl,
  }) async {
    return await repository.updateUserProfile(
      userId: userId,
      fullName: fullName,
      email: email,
      phone: phone,
      photoUrl: photoUrl,
    );
  }
}