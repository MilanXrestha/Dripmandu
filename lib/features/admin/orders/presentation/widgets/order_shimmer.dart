import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../shared/presentation/widgets/shimmer_widget.dart';

class OrderShimmerList extends StatelessWidget {
  final int itemCount;

  const OrderShimmerList({
    Key? key,
    this.itemCount = 5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: itemCount,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) => _buildOrderShimmer(context),
    );
  }

  Widget _buildOrderShimmer(BuildContext context) {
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
                Row(
                  children: [
                    ShimmerWidget(
                      width: 18.w,
                      height: 18.h,
                      borderRadius: BorderRadius.circular(9.r),
                    ),
                    SizedBox(width: 8.w),
                    ShimmerWidget(
                      width: 120.w,
                      height: 18.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ],
                ),
                ShimmerWidget(
                  width: 24.w,
                  height: 24.h,
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerWidget(
                  width: 100.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                ShimmerWidget(
                  width: 80.w,
                  height: 24.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ShimmerWidget(
                      width: 60.w,
                      height: 16.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    SizedBox(width: 8.w),
                    ShimmerWidget(
                      width: 80.w,
                      height: 24.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ],
                ),
                ShimmerWidget(
                  width: 80.w,
                  height: 20.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerWidget(
                  width: 60.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                ShimmerWidget(
                  width: 80.w,
                  height: 24.h,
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