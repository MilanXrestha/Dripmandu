import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthResetPasswordSent extends AuthState {
  const AuthResetPasswordSent();
}

class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  // Keep a message field (UI reads state.message)
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}

// Phone verification state
class AuthPhoneCodeSent extends AuthState {
  final String verificationId;
  final int? resendToken;

  const AuthPhoneCodeSent({
    required this.verificationId,
    this.resendToken,
  });

  @override
  List<Object?> get props => [verificationId, resendToken];
}