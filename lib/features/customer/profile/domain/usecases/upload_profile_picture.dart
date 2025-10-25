import 'dart:io';
import '../repositories/profile_repository.dart';

class UploadProfilePicture {
  final ProfileRepository repository;

  UploadProfilePicture(this.repository);

  Future<String> call(File imageFile, String userId) async {
    return await repository.uploadProfilePicture(imageFile, userId);
  }
}