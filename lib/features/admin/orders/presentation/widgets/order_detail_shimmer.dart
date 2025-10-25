import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../shared/presentation/widgets/shimmer_widget.dart';

class OrderDetailShimmer extends StatelessWidget {
  const OrderDetailShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderSummaryShimmer(),
          SizedBox(height: 24.h),
          _buildOrderItemsShimmer(),
          SizedBox(height: 24.h),
          _buildShippingInformationShimmer(),
          SizedBox(height: 24.h),
          _buildPaymentInformationShimmer(),
          SizedBox(height: 36.h),
          _buildActionsShimmer(),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryShimmer() {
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
                ShimmerWidget(
                  width: 80.w,
                  height: 28.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerWidget(
                  width: 150.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                ShimmerWidget(
                  width: 100.w,
                  height: 18.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerWidget(
                  width: 120.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                ShimmerWidget(
                  width: 60.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemsShimmer() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerWidget(
              width: 120.w,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 2,
              separatorBuilder: (context, index) => Divider(height: 24.h),
              itemBuilder: (context, index) => _buildOrderItemShimmer(),
            ),
            Divider(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ShimmerWidget(
                      width: 120.w,
                      height: 16.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    SizedBox(height: 4.h),
                    ShimmerWidget(
                      width: 100.w,
                      height: 16.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    SizedBox(height: 4.h),
                    ShimmerWidget(
                      width: 150.w,
                      height: 18.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemShimmer() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerWidget(
          width: 80.w,
          height: 80.w,
          borderRadius: BorderRadius.circular(8.r),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerWidget(
                width: double.infinity,
                height: 18.h,
                borderRadius: BorderRadius.circular(4.r),
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  ShimmerWidget(
                    width: 60.w,
                    height: 16.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  SizedBox(width: 8.w),
                  ShimmerWidget(
                    width: 60.w,
                    height: 16.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShimmerWidget(
                    width: 120.w,
                    height: 16.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  ShimmerWidget(
                    width: 80.w,
                    height: 18.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShippingInformationShimmer() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerWidget(
              width: 180.w,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: 150.w,
              height: 18.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 8.h),
            ShimmerWidget(
              width: 120.w,
              height: 16.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 8.h),
            ShimmerWidget(
              width: double.infinity,
              height: 16.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 4.h),
            ShimmerWidget(
              width: 200.w,
              height: 16.h,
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
      ),
    );
  }

  Widget _buildPaymentInformationShimmer() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerWidget(
              width: 180.w,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                ShimmerWidget(
                  width: 120.w,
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
            SizedBox(height: 12.h),
            Row(
              children: [
                ShimmerWidget(
                  width: 120.w,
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
            SizedBox(height: 12.h),
            Row(
              children: [
                ShimmerWidget(
                  width: 120.w,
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
          ],
        ),
      ),
    );
  }

  Widget _buildActionsShimmer() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ShimmerWidget(
          width: 140.w,
          height: 40.h,
          borderRadius: BorderRadius.circular(8.r),
        ),
        SizedBox(width: 16.w),
        ShimmerWidget(
          width: 140.w,
          height: 40.h,
          borderRadius: BorderRadius.circular(8.r),
        ),
      ],
    );
  }
}