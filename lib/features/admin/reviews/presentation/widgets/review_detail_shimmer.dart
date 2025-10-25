import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../shared/presentation/widgets/shimmer_widget.dart';

class ReviewDetailShimmer extends StatelessWidget {
  const ReviewDetailShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildReviewCardShimmer(),
          SizedBox(height: 24.h),
          _buildProductInfoCardShimmer(),
          SizedBox(height: 24.h),
          _buildActionsCardShimmer(),
        ],
      ),
    );
  }

  Widget _buildReviewCardShimmer() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerWidget(
                  width: 120.w,
                  height: 20.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                Row(
                  children: List.generate(5, (index) =>
                      Padding(
                        padding: EdgeInsets.only(right: 2.w),
                        child: ShimmerWidget(
                          width: 20.w,
                          height: 20.h,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                  ),
                ),
              ],
            ),
            Divider(height: 24.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerWidget(
                  width: 48.w,
                  height: 48.h,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerWidget(
                        width: 150.w,
                        height: 18.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      SizedBox(height: 8.h),
                      ShimmerWidget(
                        width: 120.w,
                        height: 14.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      SizedBox(height: 4.h),
                      ShimmerWidget(
                        width: 100.w,
                        height: 14.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: 120.w,
              height: 16.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 8.h),
            ShimmerWidget(
              width: double.infinity,
              height: 100.h,
              borderRadius: BorderRadius.circular(8.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: 120.w,
              height: 16.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 8.h),
            ShimmerWidget(
              width: double.infinity,
              height: 100.h,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInfoCardShimmer() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerWidget(
              width: 150.w,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            Divider(height: 24.h),
            Row(
              children: [
                ShimmerWidget(
                  width: 18.w,
                  height: 18.h,
                  borderRadius: BorderRadius.circular(9.r),
                ),
                SizedBox(width: 8.w),
                ShimmerWidget(
                  width: 80.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(width: 8.w),
                ShimmerWidget(
                  width: 150.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: 120.w,
              height: 40.h,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCardShimmer() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerWidget(
              width: 80.w,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            Divider(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ShimmerWidget(
                  width: 120.w,
                  height: 40.h,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                ShimmerWidget(
                  width: 120.w,
                  height: 40.h,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}