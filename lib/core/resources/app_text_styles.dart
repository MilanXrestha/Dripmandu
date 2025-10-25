import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Core text styles used throughout the application.
/// These styles define the typography system for the entire app.
class AppTextStyles {
  // Private constructor to prevent instantiation
  AppTextStyles._();

  /// Heading styles

  /// H1 - Largest heading style for main page titles
  static TextStyle get h1 => TextStyle(
    fontSize: 32.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.bold,
    height: 1.2,
    letterSpacing: -0.5,
  );

  /// H2 - Secondary heading style for section titles
  static TextStyle get h2 => TextStyle(
    fontSize: 28.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.bold,
    height: 1.25,
    letterSpacing: -0.5,
  );

  /// H3 - Heading style for subsection titles
  static TextStyle get h3 => TextStyle(
    fontSize: 24.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.bold,
    height: 1.3,
  );

  /// H4 - Heading style for card titles and important content
  static TextStyle get h4 => TextStyle(
    fontSize: 20.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  /// H5 - Fifth-level heading style for smaller section headers
  static TextStyle get h5 => TextStyle(
    fontSize: 18.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  /// H6 - Smallest heading style for minor section headers
  static TextStyle get h6 => TextStyle(
    fontSize: 16.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  /// Body text styles

  /// Large body text for important paragraphs
  static TextStyle get bodyLarge =>
      TextStyle(fontSize: 16.sp, fontFamily: "Lato", height: 1.5);

  /// Medium body text for standard paragraphs
  static TextStyle get bodyMedium =>
      TextStyle(fontSize: 14.sp, fontFamily: "Lato", height: 1.5);

  /// Small body text for captions and secondary information
  static TextStyle get bodySmall =>
      TextStyle(fontSize: 12.sp, fontFamily: "Lato", height: 1.5);

  /// Button text styles

  /// Default button text style
  static TextStyle get button => TextStyle(
    fontSize: 16.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.5,
  );

  /// Large button text style
  static TextStyle get buttonLarge => TextStyle(
    fontSize: 16.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.5,
  );

  /// Medium button text style
  static TextStyle get buttonMedium => TextStyle(
    fontSize: 14.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.5,
  );

  /// Small button text style
  static TextStyle get buttonSmall => TextStyle(
    fontSize: 12.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.5,
  );

  /// Label text styles

  /// Large label style for form field headers
  static TextStyle get labelLarge => TextStyle(
    fontSize: 14.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  /// Medium label style for secondary labels
  static TextStyle get labelMedium => TextStyle(
    fontSize: 12.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  /// Small label style for tertiary labels
  static TextStyle get labelSmall => TextStyle(
    fontSize: 11.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  /// Caption text for secondary information
  static TextStyle get caption => TextStyle(
    fontSize: 12.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0.4,
  );

  /// Overline text for special headers
  static TextStyle get overline => TextStyle(
    fontSize: 10.sp,
    fontFamily: "Lato",
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 1.5,
  );
}
