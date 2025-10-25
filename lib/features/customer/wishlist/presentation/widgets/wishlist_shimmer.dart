import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';

/// Loading shimmer effect for wishlist screen
/// Displays animated placeholder cards while data is being fetched
class WishlistShimmer extends StatelessWidget {
  const WishlistShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: 5,
      separatorBuilder: (_, __) => SizedBox(height: 12.h),
      itemBuilder: (context, index) => _buildItemShimmer(context),
    );
  }

  /// Builds individual shimmer item card matching the actual card layout
  Widget _buildItemShimmer(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.colors.textSecondary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image shimmer
          _ShimmerBox(
            width: 100.w,
            height: 100.h,
            borderRadius: BorderRadius.circular(12.r),
          ),

          SizedBox(width: 12.w),

          // Product details shimmer
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product name shimmer
                _ShimmerBox(
                  width: double.infinity,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 8.h),

                // Secondary text shimmer
                _ShimmerBox(
                  width: 120.w,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 12.h),

                // Price shimmer
                _ShimmerBox(
                  width: 80.w,
                  height: 20.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 8.h),

                // Badge shimmer
                _ShimmerBox(
                  width: 60.w,
                  height: 12.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
          ),

          SizedBox(width: 12.w),

          // Remove button shimmer
          _ShimmerBox(
            width: 36.r,
            height: 36.r,
            borderRadius: BorderRadius.circular(8.r),
          ),
        ],
      ),
    );
  }
}

/// Animated shimmer box component
/// Creates a smooth gradient animation effect for loading placeholders
class _ShimmerBox extends StatefulWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const _ShimmerBox({
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Create repeating animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // Configure animation with smooth easing
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(8.r),
            // Animated gradient that moves across the shimmer box
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: isDarkMode
                  ? [
                const Color(0xFF1A1D22),
                const Color(0xFF2A2D32),
                const Color(0xFF1A1D22),
              ]
                  : [
                const Color(0xFFE0E0E0),
                const Color(0xFFF5F5F5),
                const Color(0xFFE0E0E0),
              ],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientRotation(_animation.value),
            ),
          ),
        );
      },
    );
  }
}