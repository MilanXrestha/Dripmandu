import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors_extension.dart';

class SocialAuthButton extends StatelessWidget {
  final VoidCallback onTap;
  final String iconPath;
  final bool isDarkMode;
  final double width;
  final double height;
  final ColorFilter? colorFilter;

  const SocialAuthButton({
    super.key,
    required this.onTap,
    required this.iconPath,
    required this.isDarkMode,
    this.width = 24.0,
    this.height = 24.0,
    this.colorFilter,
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
            child: SvgPicture.asset(
              iconPath,
              width: width.w,
              height: height.w,
              colorFilter: colorFilter,
            ),
          ),
        ),
      ),
    );
  }
}