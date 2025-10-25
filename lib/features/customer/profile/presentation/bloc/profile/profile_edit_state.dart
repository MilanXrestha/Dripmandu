import 'package:equatable/equatable.dart';
import '../../../../authentication/domain/entities/user.dart';

abstract class ProfileEditState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProfileEditInitial extends ProfileEditState {}

class ProfileEditLoading extends ProfileEditState {}

class ProfileEditImageUploading extends ProfileEditState {
  final double progress;

  ProfileEditImageUploading({this.progress = 0.5});

  @override
  List<Object?> get props => [progress];
}

// Separate state for image upload success (doesn't trigger pop)
class ProfileEditImageUploadSuccess extends ProfileEditState {
  final String message;
  final String imageUrl;

  ProfileEditImageUploadSuccess({
    required this.message,
    required this.imageUrl,
  });

  @override
  List<Object?> get props => [message, imageUrl];
}

class ProfileEditSuccess extends ProfileEditState {
  final String message;
  final User? user;
  final bool shouldPop; // Add flag to control popping

  ProfileEditSuccess({
    required this.message,
    this.user,
    this.shouldPop = true, // Default to true for backward compatibility
  });

  @override
  List<Object?> get props => [message, user, shouldPop];
}

class ProfileEditError extends ProfileEditState {
  final String message;

  ProfileEditError({required this.message});

  @override
  List<Object?> get props => [message];
}

class PasswordProviderChecked extends ProfileEditState {
  final bool hasPassword;

  PasswordProviderChecked({required this.hasPassword});

  @override
  List<Object?> get props => [hasPassword];
}