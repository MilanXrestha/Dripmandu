import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/presentation/widgets/shimmer_widget.dart';

class UserShimmerList extends StatelessWidget {
  final int itemCount;

  const UserShimmerList({
    Key? key,
    this.itemCount = 5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: itemCount,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) => _buildUserShimmer(context),
    );
  }

  Widget _buildUserShimmer(BuildContext context) {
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
                // Updated for circular profile image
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
                        width: 200.w,
                        height: 14.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      SizedBox(height: 8.h),
                      ShimmerWidget(
                        width: 120.w,
                        height: 14.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ],
                  ),
                ),
                ShimmerWidget(
                  width: 24.w,
                  height: 24.h,
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerWidget(
                  width: 80.w,
                  height: 24.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                ShimmerWidget(
                  width: 100.w,
                  height: 14.h,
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