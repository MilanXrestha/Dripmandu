import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../../../core/theme/app_colors_extension.dart';

class DashboardShimmer extends StatelessWidget {
  const DashboardShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatsGridShimmer(context),
        SizedBox(height: 32.h),
        _buildSectionHeaderShimmer(context),
        SizedBox(height: 20.h),
        _buildOrderStatusCardsShimmer(context),
        SizedBox(height: 32.h),
        _buildSectionHeaderWithButtonShimmer(context),
        SizedBox(height: 20.h),
        _buildRecentOrdersTableShimmer(context),
      ],
    );
  }

  Widget _buildStatsGridShimmer(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        int crossAxisCount;
        double childAspectRatio;

        if (sizingInformation.isDesktop) {
          crossAxisCount = 4;
          childAspectRatio = 1.5;
        } else if (sizingInformation.isTablet) {
          crossAxisCount = 3;
          childAspectRatio = 1.4;
        } else {
          crossAxisCount = 2;
          childAspectRatio = 1.3;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20.w,
            mainAxisSpacing: 20.h,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: 12,
          itemBuilder: (context, index) {
            return _buildShimmerItem(
              context: context,
              height: 100.h,
              borderRadius: 16.r,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildShimmerBox(
                      context: context,
                      width: 42.w,
                      height: 42.h,
                      borderRadius: 12.r,
                    ),
                    SizedBox(height: 12.h),
                    _buildShimmerBox(
                      context: context,
                      width: 80.w,
                      height: 24.h,
                      borderRadius: 4.r,
                    ),
                    SizedBox(height: 8.h),
                    _buildShimmerBox(
                      context: context,
                      width: 100.w,
                      height: 16.h,
                      borderRadius: 4.r,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSectionHeaderShimmer(BuildContext context) {
    return _buildShimmerBox(
      context: context,
      width: 200.w,
      height: 30.h,
      borderRadius: 6.r,
    );
  }

  Widget _buildSectionHeaderWithButtonShimmer(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildShimmerBox(
          context: context,
          width: 180.w,
          height: 30.h,
          borderRadius: 6.r,
        ),
        _buildShimmerBox(
          context: context,
          width: 140.w,
          height: 36.h,
          borderRadius: 8.r,
        ),
      ],
    );
  }

  Widget _buildOrderStatusCardsShimmer(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final containerWidth = constraints.maxWidth;
        final cardWidth = (containerWidth - (5 * 12.w)) / 6;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            6,
            (index) => _buildShimmerItem(
              context: context,
              width: cardWidth,
              height: 90.h,
              borderRadius: 12.r,
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentOrdersTableShimmer(BuildContext context) {
    return _buildShimmerItem(
      context: context,
      height: 400.h,
      borderRadius: 16.r,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            _buildShimmerBox(context: context, height: 40.h, borderRadius: 8.r),
            SizedBox(height: 12.h),
            ...List.generate(
              5,
              (index) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _buildShimmerBox(
                  context: context,
                  height: 60.h,
                  borderRadius: 8.r,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerItem({
    required BuildContext context,
    double? width,
    required double height,
    required double borderRadius,
    Widget? child,
  }) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withOpacity(0.1)
              : Colors.grey.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildShimmerBox({
    required BuildContext context,
    double? width,
    required double height,
    required double borderRadius,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[800] : Colors.grey[300],
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
