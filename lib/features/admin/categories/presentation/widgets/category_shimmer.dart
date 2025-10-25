import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A shimmer loading placeholder for the category grid.
///
/// This widget displays animated shimmer effects in the shape of category cards
/// while categories are loading, providing visual feedback to the user.
class CategoryShimmerGrid extends StatelessWidget {
  final int itemCount;
  final int crossAxisCount;

  const CategoryShimmerGrid({
    super.key,
    this.itemCount = 8,
    this.crossAxisCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 20.w,
        mainAxisSpacing: 20.h,
        childAspectRatio: 0.8,
      ),
      itemCount: itemCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return _buildShimmerCard(context);
      },
    );
  }

  /// Builds a single shimmer category card
  Widget _buildShimmerCard(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withAlpha(38), // Alpha 0.15
                      Colors.white.withAlpha(13), // Alpha 0.05
                    ]
                  : [
                      Colors.white.withAlpha(230), // Alpha 0.9
                      Colors.white.withAlpha(153), // Alpha 0.6
                    ],
            ),
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withAlpha(51) // Alpha 0.2
                  : Colors.black.withAlpha(25), // Alpha 0.1
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDarkMode ? Colors.black : Colors.grey.shade300)
                    .withAlpha(51), // Alpha 0.2
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image placeholder
              Expanded(
                flex: 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24.r),
                    topRight: Radius.circular(24.r),
                  ),
                  child: ShimmerWidget(
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24.r),
                      topRight: Radius.circular(24.r),
                    ),
                  ),
                ),
              ),

              // Content placeholders
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title placeholder
                      ShimmerWidget(
                        width: double.infinity,
                        height: 16.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      SizedBox(height: 8.h),

                      // Subtitle placeholder
                      ShimmerWidget(
                        width: 120.w,
                        height: 13.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      SizedBox(height: 12.h),

                      // Description placeholders
                      Expanded(
                        child: Column(
                          children: [
                            ShimmerWidget(
                              width: double.infinity,
                              height: 12.h,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            SizedBox(height: 4.h),
                            ShimmerWidget(
                              width: double.infinity,
                              height: 12.h,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            SizedBox(height: 4.h),
                            ShimmerWidget(
                              width: 100.w,
                              height: 12.h,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single animated shimmer element
class ShimmerWidget extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const ShimmerWidget({
    Key? key,
    required this.width,
    required this.height,
    required this.borderRadius,
  }) : super(key: key);

  @override
  State<ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<ShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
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
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withAlpha(13), // Alpha 0.05
                      Colors.white.withAlpha(38), // Alpha 0.15
                      Colors.white.withAlpha(13), // Alpha 0.05
                    ]
                  : [
                      Colors.grey.shade300,
                      Colors.grey.shade100,
                      Colors.grey.shade300,
                    ],
              stops: [0.0, 0.5 + _animation.value * 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}
