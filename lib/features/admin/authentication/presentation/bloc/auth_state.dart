import 'package:equatable/equatable.dart';
import '../../domain/entities/auth_entity.dart';

/// Enum representing possible authentication states.
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

/// State class for authentication, holding status and related data, extending [Equatable].
class AuthState extends Equatable {
  final AuthStatus status;
  final AuthEntity? user;
  final String? errorMessage;
  final String email;
  final String password;
  final bool isPasswordVisible;
  final bool rememberMe;

  /// Constructs an [AuthState] with default and optional fields.
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.email = '',
    this.password = '',
    this.isPasswordVisible = false,
    this.rememberMe = false,
  });

  /// Creates a copy of the [AuthState] with optional field updates.
  AuthState copyWith({
    AuthStatus? status,
    AuthEntity? user,
    String? errorMessage,
    String? email,
    String? password,
    bool? isPasswordVisible,
    bool? rememberMe,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      email: email ?? this.email,
      password: password ?? this.password,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }

  @override
  List<Object?> get props => [
    status,
    user,
    errorMessage,
    email,
    password,
    isPasswordVisible,
    rememberMe,
  ];
}
