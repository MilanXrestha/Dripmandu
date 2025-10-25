import 'package:equatable/equatable.dart';

class FormValidationState extends Equatable {
  final String email;
  final String password;
  final String username;
  final String confirmPassword;
  final bool agreedToTerms;

  final String? emailError;
  final String? passwordError;
  final String? usernameError;
  final String? confirmPasswordError;
  final String? termsError;

  const FormValidationState({
    this.email = '',
    this.password = '',
    this.username = '',
    this.confirmPassword = '',
    this.agreedToTerms = false,
    this.emailError,
    this.passwordError,
    this.usernameError,
    this.confirmPasswordError,
    this.termsError,
  });

  bool get isLoginFormValid =>
      emailError == null &&
      passwordError == null &&
      email.isNotEmpty &&
      password.isNotEmpty;

  bool get isSignupFormValid =>
      usernameError == null &&
      emailError == null &&
      passwordError == null &&
      confirmPasswordError == null &&
      agreedToTerms &&
      username.isNotEmpty &&
      email.isNotEmpty &&
      password.isNotEmpty &&
      confirmPassword.isNotEmpty;

  FormValidationState copyWith({
    String? email,
    String? password,
    String? username,
    String? confirmPassword,
    bool? agreedToTerms,
    String? emailError,
    String? passwordError,
    String? usernameError,
    String? confirmPasswordError,
    String? termsError,
  }) {
    return FormValidationState(
      email: email ?? this.email,
      password: password ?? this.password,
      username: username ?? this.username,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      agreedToTerms: agreedToTerms ?? this.agreedToTerms,
      emailError: emailError,
      passwordError: passwordError,
      usernameError: usernameError,
      confirmPasswordError: confirmPasswordError,
      termsError: termsError,
    );
  }

  @override
  List<Object?> get props => [
    email,
    password,
    username,
    confirmPassword,
    agreedToTerms,
    emailError,
    passwordError,
    usernameError,
    confirmPasswordError,
    termsError,
  ];
}
