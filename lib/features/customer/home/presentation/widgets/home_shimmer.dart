import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

// ========================================
// COMPREHENSIVE HOME SHIMMER
// ========================================
class HomeScreenShimmer extends StatelessWidget {
  const HomeScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          // Header Shimmer
          _HomeHeaderShimmer(),

          SizedBox(height: 16.h),

          // Banner Shimmer
          ShimmerBannerLoader(),

          SizedBox(height: 24.h),

          // Category Shimmer
          ShimmerCategoryLoader(),

          SizedBox(height: 24.h),

          // Featured Products Shimmer
          ShimmerProductLoader(),

          SizedBox(height: 24.h),

          // New Arrivals Shimmer
          ShimmerProductLoader(),

          SizedBox(height: 24.h),

          // Top Rated Shimmer
          ShimmerProductLoader(),

          SizedBox(height: 24.h),

          // Best Deals Shimmer
          ShimmerProductLoader(),

          SizedBox(height: 100.h),
        ],
      ),
    );
  }
}

// ========================================
// HOME HEADER SHIMMER
// ========================================
class _HomeHeaderShimmer extends StatelessWidget {
  const _HomeHeaderShimmer();

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: MediaQuery.of(context).padding.top + 8.h,
        bottom: 16.h,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Profile Picture Shimmer
          ShimmerCircle(size: 46.r),

          SizedBox(width: 12.w),

          // Name & Greeting Shimmer
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ShimmerBox(height: 18.h, width: 150.w),
                SizedBox(height: 5.h),
                ShimmerBox(height: 13.h, width: 100.w),
              ],
            ),
          ),

          // Search Icon Shimmer
          ShimmerBox(
            height: 40.r,
            width: 40.r,
            borderRadius: 10.r,
          ),

          SizedBox(width: 8.w),

          // Notification Icon Shimmer
          ShimmerBox(
            height: 40.r,
            width: 40.r,
            borderRadius: 10.r,
          ),
        ],
      ),
    );
  }
}

// ========================================
// BANNER SHIMMER
// ========================================
class ShimmerBannerLoader extends StatelessWidget {
  const ShimmerBannerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Banner shimmer
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Shimmer.fromColors(
            baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
            highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
            child: Container(
              height: 180.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
          ),
        ),

        // Indicator dots shimmer
        SizedBox(height: 12.h),
        Shimmer.fromColors(
          baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
          highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
                  (index) => Container(
                width: index == 0 ? 20.w : 8.w,
                height: 8.h,
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4.r),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ========================================
// CATEGORY SHIMMER
// ========================================
class ShimmerCategoryLoader extends StatelessWidget {
  const ShimmerCategoryLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Header shimmer
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Shimmer.fromColors(
                baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
                child: Container(
                  height: 20.h,
                  width: 140.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4.r),
                    color: Colors.white,
                  ),
                ),
              ),
              Shimmer.fromColors(
                baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
                child: Container(
                  height: 16.h,
                  width: 60.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4.r),
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 12.h),

        // Categories shimmer
        SizedBox(
          height: 165.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: 6,
            itemBuilder: (context, index) {
              return Container(
                width: 90.w,
                margin: EdgeInsets.only(right: 12.w),
                child: Column(
                  children: [
                    Shimmer.fromColors(
                      baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                      highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
                      child: Container(
                        width: 90.w,
                        height: 120.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Shimmer.fromColors(
                      baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                      highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
                      child: Container(
                        height: 12.h,
                        width: 60.w,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4.r),
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ========================================
// PRODUCT LIST SHIMMER
// ========================================
class ShimmerProductLoader extends StatelessWidget {
  const ShimmerProductLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Header shimmer
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Shimmer.fromColors(
                baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
                child: Container(
                  height: 20.h,
                  width: 120.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4.r),
                    color: Colors.white,
                  ),
                ),
              ),
              Shimmer.fromColors(
                baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
                child: Container(
                  height: 16.h,
                  width: 60.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4.r),
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 12.h),

        // Products shimmer
        SizedBox(
          height: 240.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: 4,
            itemBuilder: (context, index) {
              return Container(
                width: 150.w,
                margin: EdgeInsets.only(right: 12.w),
                child: Shimmer.fromColors(
                  baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                  highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: Colors.white,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image shimmer
                        Container(
                          width: double.infinity,
                          height: 140.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                            color: Colors.white,
                          ),
                        ),

                        // Content shimmer
                        Padding(
                          padding: EdgeInsets.all(8.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 14.h,
                                width: double.infinity,
                                color: Colors.white,
                              ),
                              SizedBox(height: 4.h),
                              Container(
                                height: 12.h,
                                width: 80.w,
                                color: Colors.white,
                              ),
                              SizedBox(height: 8.h),
                              Container(
                                height: 16.h,
                                width: 60.w,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ========================================
// REUSABLE SHIMMER COMPONENTS
// ========================================
class ShimmerCircle extends StatelessWidget {
  final double size;

  const ShimmerCircle({
    super.key,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
      ),
    );
  }
}

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 4,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: Colors.white,
        ),
      ),
    );
  }
}

class ShimmerListTile extends StatelessWidget {
  const ShimmerListTile({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
      child: ListTile(
        leading: Container(
          width: 48.r,
          height: 48.r,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
        ),
        title: Container(
          height: 16.h,
          color: Colors.white,
        ),
        subtitle: Container(
          height: 12.h,
          width: 100.w,
          color: Colors.white,
        ),
      ),
    );
  }
}