import 'package:flutter/material.dart';
import '../resources/app_color_schemes.dart';
import '../resources/app_colors.dart';

/// Extension that provides easy access to current theme colors.
extension AppColorsExtension on BuildContext {
  /// Returns the appropriate color scheme based on current brightness
  AppColors get colors {
    final brightness = Theme.of(this).brightness;
    return brightness == Brightness.dark
        ? AppColorSchemes.dark
        : AppColorSchemes.light;
  }
}
