import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class ProfileEditEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class UploadProfilePictureEvent extends ProfileEditEvent {
  final File imageFile;
  final String userId;

  UploadProfilePictureEvent({
    required this.imageFile,
    required this.userId,
  });

  @override
  List<Object?> get props => [imageFile, userId];
}

class UpdateProfileEvent extends ProfileEditEvent {
  final String userId;
  final String? fullName;
  final String? email;
  final String? phone;

  UpdateProfileEvent({
    required this.userId,
    this.fullName,
    this.email,
    this.phone,
  });

  @override
  List<Object?> get props => [userId, fullName, email, phone];
}

class AddPasswordEvent extends ProfileEditEvent {
  final String newPassword;

  AddPasswordEvent({required this.newPassword});

  @override
  List<Object?> get props => [newPassword];
}

class UpdatePasswordEvent extends ProfileEditEvent {
  final String oldPassword;
  final String newPassword;

  UpdatePasswordEvent({
    required this.oldPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [oldPassword, newPassword];
}

class CheckPasswordProviderEvent extends ProfileEditEvent {}

class ResetProfileEditEvent extends ProfileEditEvent {}