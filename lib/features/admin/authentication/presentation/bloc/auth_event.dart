import 'package:equatable/equatable.dart';
import '../../../users/domain/entities/user_entity.dart';

/// Abstract base class for authentication-related events, extending [Equatable] for value comparison.
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Event to check the current authentication status.
class CheckAuthStatusEvent extends AuthEvent {}

/// Event to perform a login operation with email and password.
class LoginEvent extends AuthEvent {
  final String email;
  final String password;

  /// Constructs a [LoginEvent] with required email and password.
  LoginEvent({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

/// Event to update user data in the authentication state.
class UpdateUserDataEvent extends AuthEvent {
  final UserEntity user;

  /// Constructs an [UpdateUserDataEvent] with the updated user entity.
  UpdateUserDataEvent({required this.user});

  @override
  List<Object?> get props => [user];
}

/// Event to log out the current user.
class LogoutEvent extends AuthEvent {}

/// Event to trigger an automatic logout after a timeout.
class AutoLogoutEvent extends AuthEvent {}

/// Event to reset the auto-logout timer.
class ResetAutoLogoutTimerEvent extends AuthEvent {}
