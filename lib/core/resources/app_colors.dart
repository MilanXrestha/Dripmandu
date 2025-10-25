import 'package:flutter/material.dart';

/// Defines a set of colors used throughout the application for theming.
class AppColors {
  /// Primary color for main UI elements like buttons and icons.
  final Color primary;

  /// Variant of the primary color for hover or alternate states.
  final Color primaryVariant;

  /// Secondary color for accents and secondary UI elements.
  final Color secondary;

  /// Variant of the secondary color for hover or alternate states.
  final Color secondaryVariant;

  /// Background color for the application's main background.
  final Color background;

  /// Surface color for cards, dialogs, and elevated UI elements.
  final Color surface;

  /// Primary text color for main content.
  final Color textPrimary;

  /// Secondary text color for subtitles or less prominent text.
  final Color textSecondary;

  /// Color used for error states and alerts.
  final Color error;

  /// Color used for success states and confirmations.
  final Color success;

  /// Middle color for gradient transitions.
  final Color gradientMiddle;

  /// End color for gradient transitions.
  final Color gradientEnd;

  const AppColors({
    required this.primary,
    required this.primaryVariant,
    required this.secondary,
    required this.secondaryVariant,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.error,
    required this.success,
    required this.gradientMiddle,
    required this.gradientEnd,
  });

  /// Gradient transitioning from primary to primaryVariant color.
  LinearGradient get primaryGradient => LinearGradient(
    colors: [primary, primaryVariant],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient transitioning through background, gradientMiddle, and gradientEnd colors.
  LinearGradient get backgroundGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [background, gradientMiddle, gradientEnd],
  );
}