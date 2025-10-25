import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../shared/presentation/widgets/shimmer_widget.dart';

class ReviewShimmerList extends StatelessWidget {
  final int itemCount;

  const ReviewShimmerList({
    Key? key,
    this.itemCount = 5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: itemCount,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) => _buildReviewShimmer(context),
    );
  }

  Widget _buildReviewShimmer(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerWidget(
                  width: 40.w,
                  height: 40.h,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ShimmerWidget(
                            width: 150.w,
                            height: 18.h,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          ShimmerWidget(
                            width: 24.w,
                            height: 24.h,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Row(
                            children: List.generate(5, (index) =>
                                Padding(
                                  padding: EdgeInsets.only(right: 2.w),
                                  child: ShimmerWidget(
                                    width: 16.w,
                                    height: 16.h,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          ShimmerWidget(
                            width: 80.w,
                            height: 12.h,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 14.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 4.h),
            ShimmerWidget(
              width: double.infinity,
              height: 14.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 4.h),
            ShimmerWidget(
              width: 200.w,
              height: 14.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                ShimmerWidget(
                  width: 14.w,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(7.r),
                ),
                SizedBox(width: 4.w),
                ShimmerWidget(
                  width: 150.w,
                  height: 12.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}