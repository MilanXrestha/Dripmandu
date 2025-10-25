import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckStatusEvent extends AuthEvent {}

class SignInWithEmailPasswordEvent extends AuthEvent {
  final String email;
  final String password;

  const SignInWithEmailPasswordEvent({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class SignUpWithEmailPasswordEvent extends AuthEvent {
  final String email;
  final String password;
  final String displayName;

  const SignUpWithEmailPasswordEvent({
    required this.email,
    required this.password,
    required this.displayName,
  });

  @override
  List<Object?> get props => [email, password, displayName];
}

class SignInWithGoogleEvent extends AuthEvent {}

class SignInWithFacebookEvent extends AuthEvent {}

class VerifyPhoneNumberEvent extends AuthEvent {
  final String phoneNumber;

  const VerifyPhoneNumberEvent({required this.phoneNumber});

  @override
  List<Object?> get props => [phoneNumber];
}

class VerifyOTPEvent extends AuthEvent {
  final String verificationId;
  final String otp;

  const VerifyOTPEvent({required this.verificationId, required this.otp});

  @override
  List<Object?> get props => [verificationId, otp];
}

class ResetPasswordEvent extends AuthEvent {
  final String email;

  const ResetPasswordEvent({required this.email});

  @override
  List<Object?> get props => [email];
}

class SignOutEvent extends AuthEvent {}

// ============================================
// FCM TOKEN EVENTS - ADD THESE
// ============================================

class UpdateFcmTokenEvent extends AuthEvent {
  final String token;

  const UpdateFcmTokenEvent({required this.token});

  @override
  List<Object?> get props => [token];
}

class RemoveFcmTokenEvent extends AuthEvent {}