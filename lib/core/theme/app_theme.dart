import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../resources/app_color_schemes.dart';
import '../resources/app_text_styles.dart';

/// Defines the light and dark themes for the app with a minimal, professional design.
class AppTheme {
  AppTheme._();

  /// Light theme with a clean, minimal style inspired by Apple/Nike/Adidas.
  static ThemeData get lightTheme {
    final colors = AppColorSchemes.light;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: colors.primary,
      scaffoldBackgroundColor: colors.background,
      fontFamily: 'Lato',

      colorScheme: ColorScheme.light(
        primary: colors.primary,
        primaryContainer: colors.primaryVariant,
        secondary: colors.secondary,
        secondaryContainer: colors.secondaryVariant,
        surface: colors.surface,
        surfaceTint: Colors.transparent,
        error: colors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: colors.textPrimary,
        onError: Colors.white,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        iconTheme: IconThemeData(color: colors.textPrimary),
        titleTextStyle: AppTextStyles.h6.copyWith(color: colors.textPrimary),
      ),

      cardTheme: CardThemeData(
        color: colors.surface,
        shadowColor: Colors.black.withOpacity(0.05),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: BorderSide(color: Colors.black.withOpacity(0.08), width: 1),
        ),
      ),

      textTheme: TextTheme(
        displayLarge: AppTextStyles.h1.copyWith(color: colors.textPrimary),
        displayMedium: AppTextStyles.h2.copyWith(color: colors.textPrimary),
        displaySmall: AppTextStyles.h3.copyWith(color: colors.textPrimary),
        headlineLarge: AppTextStyles.h3.copyWith(color: colors.textPrimary),
        headlineMedium: AppTextStyles.h4.copyWith(color: colors.textPrimary),
        headlineSmall: AppTextStyles.h5.copyWith(color: colors.textPrimary),
        titleLarge: AppTextStyles.h6.copyWith(color: colors.textPrimary),
        titleMedium: AppTextStyles.labelLarge.copyWith(
          color: colors.textPrimary,
        ),
        titleSmall: AppTextStyles.labelMedium.copyWith(
          color: colors.textPrimary,
        ),
        bodyLarge: AppTextStyles.bodyLarge.copyWith(color: colors.textPrimary),
        bodyMedium: AppTextStyles.bodyMedium.copyWith(
          color: colors.textPrimary,
        ),
        bodySmall: AppTextStyles.bodySmall.copyWith(
          color: colors.textSecondary,
        ),
        labelLarge: AppTextStyles.button.copyWith(color: colors.textPrimary),
        labelMedium: AppTextStyles.buttonMedium.copyWith(
          color: colors.textPrimary,
        ),
        labelSmall: AppTextStyles.buttonSmall.copyWith(
          color: colors.textPrimary,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.primary, width: 1.5),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          textStyle: AppTextStyles.button,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: Colors.grey.shade500,
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        elevation: 0,
        titleTextStyle: AppTextStyles.h4.copyWith(color: colors.textPrimary),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: colors.textPrimary,
        ),
      ),

      dividerColor: Colors.grey.shade200,
      iconTheme: IconThemeData(color: colors.textPrimary, size: 24.sp),
    );
  }

  /// Dark theme with a professional, sleek design.
  static ThemeData get darkTheme {
    final colors = AppColorSchemes.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: colors.primary,
      scaffoldBackgroundColor: colors.background,
      fontFamily: 'Lato',

      colorScheme: ColorScheme.dark(
        primary: colors.primary,
        primaryContainer: colors.primaryVariant,
        secondary: colors.secondary,
        secondaryContainer: colors.secondaryVariant,
        surface: colors.surface,
        surfaceTint: Colors.transparent,
        error: colors.error,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        onSurface: colors.textPrimary,
        onError: Colors.white,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        iconTheme: IconThemeData(color: colors.textPrimary),
        titleTextStyle: AppTextStyles.h6.copyWith(color: colors.textPrimary),
      ),

      cardTheme: CardThemeData(
        color: colors.surface,
        shadowColor: Colors.black.withOpacity(0.3),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
        ),
      ),

      textTheme: TextTheme(
        displayLarge: AppTextStyles.h1.copyWith(color: colors.textPrimary),
        displayMedium: AppTextStyles.h2.copyWith(color: colors.textPrimary),
        displaySmall: AppTextStyles.h3.copyWith(color: colors.textPrimary),
        headlineLarge: AppTextStyles.h3.copyWith(color: colors.textPrimary),
        headlineMedium: AppTextStyles.h4.copyWith(color: colors.textPrimary),
        headlineSmall: AppTextStyles.h5.copyWith(color: colors.textPrimary),
        titleLarge: AppTextStyles.h6.copyWith(color: colors.textPrimary),
        titleMedium: AppTextStyles.labelLarge.copyWith(
          color: colors.textPrimary,
        ),
        titleSmall: AppTextStyles.labelMedium.copyWith(
          color: colors.textPrimary,
        ),
        bodyLarge: AppTextStyles.bodyLarge.copyWith(color: colors.textPrimary),
        bodyMedium: AppTextStyles.bodyMedium.copyWith(
          color: colors.textPrimary,
        ),
        bodySmall: AppTextStyles.bodySmall.copyWith(
          color: colors.textSecondary,
        ),
        labelLarge: AppTextStyles.button.copyWith(color: colors.textPrimary),
        labelMedium: AppTextStyles.buttonMedium.copyWith(
          color: colors.textPrimary,
        ),
        labelSmall: AppTextStyles.buttonSmall.copyWith(
          color: colors.textPrimary,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: Colors.black,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.primary, width: 1.5),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          textStyle: AppTextStyles.button,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: Colors.grey.shade600,
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        elevation: 24,
        titleTextStyle: AppTextStyles.h4.copyWith(color: colors.textPrimary),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: colors.textPrimary,
        ),
      ),

      dividerColor: Colors.white.withOpacity(0.1),
      iconTheme: IconThemeData(color: colors.textPrimary, size: 24.sp),
    );
  }
}
