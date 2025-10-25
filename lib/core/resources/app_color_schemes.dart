import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Defines color schemes for light and dark themes of the application.
class AppColorSchemes {
  /// Light theme color scheme with clean, neutral whites and grays.
  static const AppColors light = AppColors(
    primary: Color(0xFF1E1E1E),
    // Deep gray for icons and text
    primaryVariant: Color(0xFF2F2F2F),
    // Slightly lighter gray tone
    secondary: Color(0xFF0A84FF),
    // Vibrant blue accent
    secondaryVariant: Color(0xFF409CFF),
    // Lighter blue for hover states
    background: Color(0xFFF9FAFB),
    // Soft off-white background
    surface: Color(0xFFFFFFFF),
    // White for cards and surfaces
    textPrimary: Color(0xFF111111),
    // Deep neutral text color
    textSecondary: Color(0xFF5F6368),
    // Muted gray for secondary text
    error: Color(0xFFFF3B30),
    // Bright red for error states
    success: Color(0xFF34C759),
    // Green for success states
    gradientMiddle: Color(0xFFF3F4F6),
    // Subtle gray for gradient midtones
    gradientEnd: Color(0xFFE5E7EB), // Deeper gray for gradient ends
  );

  /// Dark theme color scheme with elegant blue-gray tones.
  static const AppColors dark = AppColors(
    primary: Color(0xFF6366F1),
    // Indigo for primary buttons and elements
    primaryVariant: Color(0xFF818CF8),
    // Lighter indigo for variations
    secondary: Color(0xFF06B6D4),
    // Cyan for secondary accents
    secondaryVariant: Color(0xFF22D3EE),
    // Lighter cyan for hover states
    background: Color(0xFF0B0C14),
    // Deep black for dark background
    surface: Color(0xFF161621),
    // Dark purple-gray for surfaces
    textPrimary: Color(0xFFF1F5F9),
    // Clean white for primary text
    textSecondary: Color(0xFF94A3B8),
    // Slate gray for secondary text
    error: Color(0xFFEF4444),
    // Red for error states
    success: Color(0xFF10B981),
    // Emerald for success states
    gradientMiddle: Color(0xFF1E1B3C),
    // Purple-blue for gradient midtones
    gradientEnd: Color(0xFF0F0F1E), // Deep purple-black for gradient ends
  );
}
