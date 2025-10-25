import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';

class GlassmorphicIconButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final bool isDarkMode;
  final String? tooltip;
  final String? label;

  const GlassmorphicIconButton({
    super.key,
    required this.onTap,
    required this.icon,
    required this.isDarkMode,
    this.tooltip,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: tooltip ?? '',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15.r),
          child: Container(
            width: label != null ? null : 45.w,
            height: 45.w,
            padding: label != null
                ? EdgeInsets.symmetric(horizontal: 12.w)
                : null,
            decoration: BoxDecoration(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.1)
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20.sp,
                  color: colors.textPrimary,
                ),
                if (label != null) ...[
                  SizedBox(width: 8.w),
                  Text(
                    label!,
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}