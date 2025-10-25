import 'package:flutter/material.dart';
import '../../generated/app_localizations.dart';

/// Service for validating user input fields using localized error messages.
class ValidationService {
  /// Validates a username input.
  /// Returns an error message if invalid, or null if valid.
  static String? validateUsername(BuildContext context, String? value) {
    final l10n = AppLocalizations.of(context)!;

    if (value == null || value.isEmpty) {
      return l10n.usernameRequired;
    }

    if (value.length < 3) {
      return l10n.usernameTooShort;
    }

    return null;
  }

  /// Validates an email input using a regex pattern.
  /// Returns an error message if invalid, or null if valid.
  static String? validateEmail(BuildContext context, String? value) {
    final l10n = AppLocalizations.of(context)!;

    if (value == null || value.isEmpty) {
      return l10n.errorInvalidEmail;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return l10n.errorInvalidEmail;
    }

    return null;
  }

  /// Validates a password input with requirements for length, uppercase, number, and symbol.
  /// Returns an error message if invalid, or null if valid.
  static String? validatePassword(BuildContext context, String? value) {
    final l10n = AppLocalizations.of(context)!;

    if (value == null || value.isEmpty) {
      return l10n.passwordRequired;
    }

    if (value.length < 6) {
      return l10n.errorPasswordTooShort;
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return l10n.passwordNeedsUppercase;
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return l10n.passwordNeedsNumber;
    }

    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return l10n.passwordNeedsSymbol;
    }

    return null;
  }

  /// Validates a confirm password input by comparing it to the original password.
  /// Returns an error message if invalid, or null if valid.
  static String? validateConfirmPassword(
    BuildContext context,
    String? value,
    String password,
  ) {
    final l10n = AppLocalizations.of(context)!;

    if (value == null || value.isEmpty) {
      return l10n.confirmPasswordRequired;
    }

    if (value != password) {
      return l10n.passwordsDoNotMatch;
    }

    return null;
  }

  /// Validates a phone number input (optional field).
  /// Returns an error message if invalid, or null if valid or empty.
  static String? validatePhone(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }

    final cleaned = value.replaceAll(RegExp(r'[\s\-()]'), '');
    if (!RegExp(r'^\+?\d+$').hasMatch(cleaned)) {
      return 'Please enter a valid phone number';
    }

    final digitsOnly = cleaned.replaceAll('+', '');
    if (digitsOnly.length < 10) {
      return 'Phone number must be at least 10 digits';
    }

    return null;
  }
}
