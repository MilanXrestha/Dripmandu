import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';

class PhoneAuthButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isDarkMode;

  const PhoneAuthButton({
    super.key,
    required this.onTap,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15.r),
        child: Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            color: isDarkMode
                ? Colors.white.withOpacity(0.08)
                : colors.surface.withOpacity(0.8),
            borderRadius: BorderRadius.circular(15.r),
            border: Border.all(
              width: 1.5,
              color: isDarkMode
                  ? Colors.white.withOpacity(0.2)
                  : colors.textSecondary.withOpacity(0.15),
            ),
            boxShadow: isDarkMode
                ? null
                : [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.phone,
              size: 24.w,
              color: colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}