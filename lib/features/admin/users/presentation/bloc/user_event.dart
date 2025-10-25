part of 'user_bloc.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class LoadUsersEvent extends UserEvent {
  const LoadUsersEvent();
}

class GetUserEvent extends UserEvent {
  final String id;

  const GetUserEvent({required this.id});

  @override
  List<Object> get props => [id];
}

class SetUserEvent extends UserEvent {
  final UserEntity user;

  const SetUserEvent(this.user);

  @override
  List<Object> get props => [user];
}

class SetUsersEvent extends UserEvent {
  final List<UserEntity> users;

  const SetUsersEvent(this.users);

  @override
  List<Object> get props => [users];
}

class RefreshUsersEvent extends UserEvent {
  const RefreshUsersEvent();
}

class UpdateUserRoleEvent extends UserEvent {
  final String id;
  final String role;

  const UpdateUserRoleEvent({required this.id, required this.role});

  @override
  List<Object> get props => [id, role];
}

class DeleteUserEvent extends UserEvent {
  final String id;

  const DeleteUserEvent({required this.id});

  @override
  List<Object> get props => [id];
}

class UpdateProfilePhotoEvent extends UserEvent {
  final String userId;
  final String imagePath;

  const UpdateProfilePhotoEvent({
    required this.userId,
    required this.imagePath,
  });

  @override
  List<Object> get props => [userId, imagePath];
}

class UpdateUserProfileEvent extends UserEvent {
  final String userId;
  final String? fullName;
  final String? email;
  final String? phone;

  const UpdateUserProfileEvent({
    required this.userId,
    this.fullName,
    this.email,
    this.phone,
  });

  @override
  List<Object?> get props => [userId, fullName, email, phone];
}

class UpdateUserPasswordEvent extends UserEvent {
  final String userId;
  final String currentPassword;
  final String newPassword;

  const UpdateUserPasswordEvent({
    required this.userId,
    required this.currentPassword,
    required this.newPassword,
  });

  @override
  List<Object> get props => [userId, currentPassword, newPassword];
}