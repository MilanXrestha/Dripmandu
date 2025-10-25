import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/presentation/widgets/shimmer_widget.dart';

class UserDetailShimmer extends StatelessWidget {
  const UserDetailShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildUserInfoCardShimmer(),
          SizedBox(height: 24.h),
          _buildAddressesCardShimmer(),
          SizedBox(height: 24.h),
          _buildActionsCardShimmer(),
        ],
      ),
    );
  }

  Widget _buildUserInfoCardShimmer() {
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
                // Updated shimmer for profile image with upload button
                Stack(
                  children: [
                    ShimmerWidget(
                      width: 80.w,
                      height: 80.h,
                      borderRadius: BorderRadius.circular(40.r),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: ShimmerWidget(
                        width: 24.w,
                        height: 24.h,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerWidget(
                        width: 150.w,
                        height: 24.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          ShimmerWidget(
                            width: 80.w,
                            height: 24.h,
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
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          ShimmerWidget(
                            width: 16.w,
                            height: 16.h,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          SizedBox(width: 8.w),
                          ShimmerWidget(
                            width: 200.w,
                            height: 16.h,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          ShimmerWidget(
                            width: 16.w,
                            height: 16.h,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          SizedBox(width: 8.w),
                          ShimmerWidget(
                            width: 120.w,
                            height: 16.h,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(height: 32.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerWidget(
                      width: 60.w,
                      height: 14.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    SizedBox(height: 4.h),
                    ShimmerWidget(
                      width: 120.w,
                      height: 16.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ShimmerWidget(
                      width: 100.w,
                      height: 14.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    SizedBox(height: 4.h),
                    ShimmerWidget(
                      width: 150.w,
                      height: 16.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerWidget(
                  width: 80.w,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 4.h),
                ShimmerWidget(
                  width: double.infinity,
                  height: 36.h,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Rest of the code remains the same
  Widget _buildAddressesCardShimmer() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerWidget(
              width: 100.w,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            for (int i = 0; i < 2; i++) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShimmerWidget(
                        width: 100.w,
                        height: 18.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      ShimmerWidget(
                        width: 80.w,
                        height: 24.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  ShimmerWidget(
                    width: 150.w,
                    height: 16.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  SizedBox(height: 4.h),
                  ShimmerWidget(
                    width: 120.w,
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
                  SizedBox(height: 4.h),
                  ShimmerWidget(
                    width: 100.w,
                    height: 14.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ],
              ),
              if (i < 1) Divider(height: 24.h),
            ],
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
            SizedBox(height: 16.h),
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