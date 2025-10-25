import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';

/// A shimmer loading placeholder for the banner list.
///
/// This widget displays animated shimmer effects in the shape of banner cards
/// while banners are loading, providing visual feedback to the user.
class BannerShimmerList extends StatelessWidget {
  const BannerShimmerList({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      // Configure a 2-column grid layout for shimmer cards
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Two cards per row
        crossAxisSpacing: 20.w,
        mainAxisSpacing: 20.h,
        childAspectRatio: 0.8,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      // Show 6 shimmer items (3 rows of 2)
      itemBuilder: (context, index) {
        // Build individual shimmer card
        return _buildShimmerCard(context);
      },
    );
  }

  /// Builds a single shimmer card with placeholders for image and content.
  Widget _buildShimmerCard(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24.r),
      child: BackdropFilter(
        // Apply blur effect for a frosted glass appearance
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            // Gradient background for shimmer effect
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withOpacity(0.15),
                      Colors.white.withOpacity(0.05),
                    ]
                  : [
                      Colors.white.withOpacity(0.9),
                      Colors.white.withOpacity(0.6),
                    ],
            ),
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.2)
                  : Colors.black.withOpacity(0.1),
              width: 1,
            ),
            boxShadow: [
              // Shadow for depth effect
              BoxShadow(
                color: (isDarkMode ? Colors.black : Colors.grey.shade300)
                    .withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image placeholder section
              Expanded(flex: 3, child: _buildShimmerBox(context)),

              // Content placeholders section
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title placeholder
                      _buildShimmerBox(context, height: 24.h),
                      SizedBox(height: 12.h),

                      // Subtitle placeholder
                      _buildShimmerBox(context, height: 16.h, width: 160.w),
                      SizedBox(height: 16.h),

                      // Badge placeholders
                      Row(
                        children: [
                          _buildShimmerBox(context, height: 32.h, width: 80.w),
                          SizedBox(width: 12.w),
                          _buildShimmerBox(context, height: 32.h, width: 60.w),
                        ],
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

  /// Builds a shimmer box placeholder with customizable dimensions.
  ///
  /// The [width] and [height] parameters allow specifying the size of the shimmer box.
  /// If not provided, the box takes up the full available space.
  Widget _buildShimmerBox(
    BuildContext context, {
    double? width,
    double? height,
  }) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      decoration: BoxDecoration(
        // Gradient for shimmer animation effect
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDarkMode
              ? [
                  colors.primary.withOpacity(0.2),
                  colors.primary.withOpacity(0.1),
                ]
              : [
                  Colors.grey.shade300.withOpacity(0.5),
                  Colors.grey.shade100.withOpacity(0.3),
                ],
        ),
        borderRadius: BorderRadius.circular(8.r),
      ),
    );
  }
}
