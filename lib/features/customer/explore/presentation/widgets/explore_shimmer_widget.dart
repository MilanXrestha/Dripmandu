import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';

class ExploreShimmer extends StatelessWidget {
  const ExploreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        // Top spacer for app bar
        SliverToBoxAdapter(
          child: SizedBox(height: MediaQuery.of(context).padding.top + 60.h),
        ),

        // Filter bar shimmer
        SliverToBoxAdapter(
          child: _buildFilterBarShimmer(context),
        ),

        // Category chips shimmer
        SliverToBoxAdapter(
          child: _buildCategoryChipsShimmer(context),
        ),

        // Product grid shimmer
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.62,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
            ),
            delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildProductCardShimmer(context),
              childCount: 6, // Reduced to prevent overflow
            ),
          ),
        ),

        // Bottom padding to prevent overflow
        SliverToBoxAdapter(
          child: SizedBox(height: 20.h),
        ),
      ],
    );
  }

  // ========================================
  // FILTER BAR SHIMMER
  // ========================================
  Widget _buildFilterBarShimmer(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      color: context.colors.background, // Same as screen background
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                _ShimmerBox(
                  width: 18.w,
                  height: 18.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(width: 8.w),
                _ShimmerBox(
                  width: 100.w,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          _ShimmerBox(
            width: 90.w,
            height: 40.h,
            borderRadius: BorderRadius.circular(12.r),
          ),
        ],
      ),
    );
  }

  // ========================================
  // CATEGORY CHIPS SHIMMER
  // ========================================
  Widget _buildCategoryChipsShimmer(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 12.h),
        SizedBox(
          height: 45.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 6,
            separatorBuilder: (_, __) => SizedBox(width: 8.w),
            itemBuilder: (context, index) {
              final width = index == 0 ? 60.w : (80.w + (index * 10.w));
              return _ShimmerBox(
                width: width,
                height: 36.h,
                borderRadius: BorderRadius.circular(22.r),
              );
            },
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  // ========================================
  // PRODUCT CARD SHIMMER
  // ========================================
  Widget _buildProductCardShimmer(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.colors.textSecondary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image shimmer
          _ShimmerBox(
            width: double.infinity,
            height: 140.h, // Reduced height
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(16.r),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(10.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Category shimmer
                _ShimmerBox(
                  width: 60.w,
                  height: 10.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),

                SizedBox(height: 6.h),

                // Title shimmer
                _ShimmerBox(
                  width: double.infinity,
                  height: 12.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),

                SizedBox(height: 4.h),

                // Subtitle shimmer
                _ShimmerBox(
                  width: 80.w,
                  height: 10.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),

                SizedBox(height: 8.h),

                // Rating shimmer
                _ShimmerBox(
                  width: 60.w,
                  height: 10.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),

                SizedBox(height: 8.h),

                // Price shimmer
                Row(
                  children: [
                    _ShimmerBox(
                      width: 50.w,
                      height: 14.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    SizedBox(width: 6.w),
                    _ShimmerBox(
                      width: 35.w,
                      height: 10.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ========================================
// SHIMMER BOX COMPONENT (Built-in Animation)
// ========================================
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
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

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