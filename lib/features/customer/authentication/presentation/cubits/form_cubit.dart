import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/validation_service.dart';
import '../../../../../generated/app_localizations.dart';
import 'form_state.dart';

class FormCubit extends Cubit<FormValidationState> {
  final BuildContext context;

  FormCubit(this.context) : super(const FormValidationState());

  void updateEmail(String email) {
    emit(state.copyWith(email: email, emailError: null));
  }

  void updatePassword(String password) {
    emit(state.copyWith(password: password, passwordError: null));
  }

  void updateUsername(String username) {
    emit(state.copyWith(username: username, usernameError: null));
  }

  void updateConfirmPassword(String confirmPassword) {
    emit(state.copyWith(
      confirmPassword: confirmPassword,
      confirmPasswordError: null,
    ));
  }

  void updateTermsAgreement(bool agreed) {
    emit(state.copyWith(agreedToTerms: agreed, termsError: null));
  }

  bool validateLoginForm() {
    final emailError = ValidationService.validateEmail(context, state.email);
    final passwordError = ValidationService.validatePassword(context, state.password);

    // Important: Emit a new state to trigger UI rebuild with errors
    emit(state.copyWith(
      emailError: emailError,
      passwordError: passwordError,
    ));

    return emailError == null && passwordError == null;
  }

  bool validateSignupForm() {
    final l10n = AppLocalizations.of(context)!;

    final usernameError = ValidationService.validateUsername(context, state.username);
    final emailError = ValidationService.validateEmail(context, state.email);
    final passwordError = ValidationService.validatePassword(context, state.password);
    final confirmPasswordError = ValidationService.validateConfirmPassword(
        context,
        state.confirmPassword,
        state.password
    );

    final termsError = !state.agreedToTerms ? l10n.agreeTermsError : null;

    // Important: Emit a new state to trigger UI rebuild with errors
    emit(state.copyWith(
      usernameError: usernameError,
      emailError: emailError,
      passwordError: passwordError,
      confirmPasswordError: confirmPasswordError,
      termsError: termsError,
    ));

    return usernameError == null &&
        emailError == null &&
        passwordError == null &&
        confirmPasswordError == null &&
        state.agreedToTerms;
  }

  void resetForm() {
    emit(const FormValidationState());
  }
}