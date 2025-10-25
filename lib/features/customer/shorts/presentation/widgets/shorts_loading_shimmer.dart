import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

/// Skeleton loading animation for shorts feed
/// Displays placeholder UI while content loads
class ShortsLoadingShimmer extends StatelessWidget {
  const ShortsLoadingShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Shimmer.fromColors(
        baseColor: Colors.grey[900]!,
        highlightColor: Colors.grey[800]!,
        child: Column(
          children: [
            // Video area shimmer
            Expanded(
              child: Container(
                color: Colors.grey[900],
              ),
            ),

            // Bottom info shimmer
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title shimmer
                  Container(
                    height: 20.h,
                    width: double.infinity,
                    color: Colors.grey[900],
                  ),
                  SizedBox(height: 8.h),

                  // Description shimmer
                  Container(
                    height: 16.h,
                    width: 200.w,
                    color: Colors.grey[900],
                  ),
                  SizedBox(height: 16.h),

                  // Product card shimmer
                  Row(
                    children: [
                      Container(
                        height: 40.w,
                        width: 40.w,
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 14.h,
                              width: 150.w,
                              color: Colors.grey[900],
                            ),
                            SizedBox(height: 4.h),
                            Container(
                              height: 12.h,
                              width: 80.w,
                              color: Colors.grey[900],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}