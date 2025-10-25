import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';

class GlassmorphicTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final IconData prefixIcon;
  final bool isDarkMode;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? errorText;
  final Function(String)? onChanged;

  const GlassmorphicTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    required this.isDarkMode,
    this.obscureText = false,
    this.suffixIcon,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            style: TextStyle(
              fontFamily: 'Lato',
              color: colors.textPrimary,
            ),
            onChanged: onChanged,
            decoration: InputDecoration(
              // Label styling
              labelText: labelText,
              labelStyle: TextStyle(
                fontFamily: 'Lato',
                color: colors.textSecondary,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,

              // Icon styling
              prefixIcon: Icon(
                prefixIcon,
                color: colors.textSecondary,
                size: 22.sp,
              ),
              suffixIcon: suffixIcon,

              // Padding
              contentPadding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 18.h,
              ),

              // Border styling
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.r),
                borderSide: BorderSide(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.2)
                      : colors.textSecondary.withOpacity(0.25),
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.r),
                borderSide: BorderSide(
                  color: colors.primary,
                  width: 2.0,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.r),
                borderSide: BorderSide(
                  color: colors.error.withOpacity(0.7),
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.r),
                borderSide: BorderSide(
                  color: colors.error,
                  width: 2.0,
                ),
              ),

              // Background filling
              filled: true,
              fillColor: isDarkMode
                  ? Colors.white.withOpacity(0.04) // Very subtle in dark mode
                  : colors.surface.withOpacity(0.5), // White in light mode
            ),
          ),
        ),

        // Error message displayed below the field
        if (errorText != null)
          Padding(
            padding: EdgeInsets.only(left: 16.w, top: 8.h),
            child: Text(
              errorText!,
              style: TextStyle(
                color: colors.error,
                fontSize: 12.sp,
                fontFamily: 'Lato',
              ),
            ),
          ),
      ],
    );
  }
}