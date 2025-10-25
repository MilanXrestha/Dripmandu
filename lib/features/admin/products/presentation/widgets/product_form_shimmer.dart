import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/theme/app_colors_extension.dart';

class ProductFormShimmer extends StatelessWidget {
  const ProductFormShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    return Column(
      children: [
        // Basic Info section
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
        SizedBox(height: 24.h),

        // Pricing section
        _buildShimmerSection(
          context,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildFieldShimmer()),
                  SizedBox(width: 16.w),
                  Expanded(child: _buildFieldShimmer()),
                ],
              ),
              SizedBox(height: 20.h),
              _buildFieldShimmer(),
            ],
          ),
        ),
        SizedBox(height: 24.h),

        // Category section
        _buildShimmerSection(
          context,
          child: _buildFieldShimmer(),
        ),
        SizedBox(height: 24.h),

        // Features section
        _buildShimmerSection(
          context,
          child: Column(
            children: List.generate(4, (index) =>
                Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _buildShimmerBox(double.infinity, 56.h),
                ),
            ),
          ),
        ),
        SizedBox(height: 24.h),

        // Images section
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

        // Buttons section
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
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withOpacity(0.15)
              : Colors.grey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: child,
    );
  }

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

  Widget _buildShimmerBox(double width, double height) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }
}