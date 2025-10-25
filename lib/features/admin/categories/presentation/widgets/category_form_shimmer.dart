import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/theme/app_colors_extension.dart';

/// A shimmer loading placeholder for the category form.
///
/// This widget displays animated shimmer effects in the shape of the category form
/// while data is loading, providing visual feedback to the user.
class CategoryFormShimmer extends StatelessWidget {
  const CategoryFormShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Image upload section shimmer
        _buildShimmerSection(
          context,
          child: Column(
            children: [
              _buildShimmerBox(120.w, 18.h),
              SizedBox(height: 16.h),
              _buildShimmerBox(200.w, 200.h),
            ],
          ),
        ),
        SizedBox(height: 32.h),

        // Form fields section shimmer
        _buildShimmerSection(
          context,
          child: Column(
            children: [
              _buildFieldShimmer(),
              SizedBox(height: 20.h),
              _buildFieldShimmer(),
              SizedBox(height: 20.h),
              _buildFieldShimmer(height: 100.h),
              SizedBox(height: 20.h),
              _buildFieldShimmer(height: 100.h),
            ],
          ),
        ),
        SizedBox(height: 32.h),

        // Buttons section shimmer
        Row(
          children: [
            Expanded(child: _buildShimmerBox(double.infinity, 56.h)),
            SizedBox(width: 16.w),
            Expanded(child: _buildShimmerBox(double.infinity, 56.h)),
          ],
        ),
      ],
    );
  }

  /// Builds a container with shimmer children
  Widget _buildShimmerSection(BuildContext context, {required Widget child}) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20), // Alpha 0.08
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38) // Alpha 0.15
              : Colors.grey.withAlpha(25), // Alpha 0.1
          width: 1,
        ),
      ),
      child: child,
    );
  }

  /// Builds a field shimmer with label and input
  Widget _buildFieldShimmer({double? height}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildShimmerBox(120.w, 14.h),
        SizedBox(height: 8.h),
        _buildShimmerBox(double.infinity, height ?? 56.h),
      ],
    );
  }

  /// Builds a single shimmer box of specified dimensions
  Widget _buildShimmerBox(double width, double height) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }
}
