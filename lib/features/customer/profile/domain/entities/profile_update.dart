import 'package:equatable/equatable.dart';

class ProfileUpdate extends Equatable {
  final String? fullName;
  final String? email;
  final String? phone;
  final String? photoUrl;

  const ProfileUpdate({
    this.fullName,
    this.email,
    this.phone,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [fullName, email, phone, photoUrl];
}

class PasswordUpdate extends Equatable {
  final String? oldPassword;
  final String newPassword;
  final bool isAddingPassword;

  const PasswordUpdate({
    this.oldPassword,
    required this.newPassword,
    this.isAddingPassword = false,
  });

  @override
  List<Object?> get props => [oldPassword, newPassword, isAddingPassword];
}