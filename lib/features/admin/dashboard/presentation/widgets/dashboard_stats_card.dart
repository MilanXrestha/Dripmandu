import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/assets.gen.dart';

class DashboardStatsCard extends StatefulWidget {
  final String title;
  final String value;
  final SvgGenImage? svgIcon; // CHANGED: Made optional
  final IconData? materialIcon; // NEW: Added Material icon support
  final Color color;
  final VoidCallback onTap;
  final bool isMaterialIcon; // NEW: Flag to determine icon type

  const DashboardStatsCard({
    super.key,
    required this.title,
    required this.value,
    this.svgIcon,
    this.materialIcon,
    required this.color,
    required this.onTap,
    this.isMaterialIcon = false, // NEW: Default to SVG
  });

  @override
  State<DashboardStatsCard> createState() => _DashboardStatsCardState();
}

class _DashboardStatsCardState extends State<DashboardStatsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _elevationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _elevationAnimation = Tween<double>(begin: 0, end: 4).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _hoverController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _hoverController.reverse();
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _hoverController,
          builder: (context, child) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                color: isDarkMode ? colors.surface : Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: widget.color.withOpacity(_isHovered ? 0.6 : 0.4),
                  width: _isHovered ? 2.0 : 1.5,
                ),
                boxShadow: [
                  if (!isDarkMode)
                    BoxShadow(
                      color: widget.color.withOpacity(_isHovered ? 0.25 : 0.15),
                      blurRadius: _elevationAnimation.value * 2 + 6,
                      spreadRadius: _elevationAnimation.value * 0.3,
                      offset: Offset(0, _elevationAnimation.value * 0.5 + 2),
                    ),
                ],
              ),
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(isDarkMode ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: widget.color.withOpacity(0.3),
                        width: 1.0,
                      ),
                    ),
                    child: _buildIcon(), // CHANGED: Use dynamic icon builder
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    widget.value,
                    style: TextStyle(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.w700,
                      color: widget.color.withOpacity(0.9),
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.9)
                          : colors.textPrimary.withOpacity(0.8),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // NEW: Dynamic icon builder
  Widget _buildIcon() {
    if (widget.isMaterialIcon && widget.materialIcon != null) {
      return Icon(
        widget.materialIcon!,
        size: 28.w,
        color: widget.color,
      );
    } else if (widget.svgIcon != null) {
      return SvgPicture.asset(
        widget.svgIcon!.path,
        width: 28.w,
        height: 28.h,
        colorFilter: ColorFilter.mode(
          widget.color,
          BlendMode.srcIn,
        ),
      );
    } else {
      // Fallback icon
      return Icon(
        Icons.help_outline,
        size: 28.w,
        color: widget.color,
      );
    }
  }
}