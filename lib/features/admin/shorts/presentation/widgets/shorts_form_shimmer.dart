import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../shared/presentation/widgets/shimmer_widget.dart';

class ShortFormShimmer extends StatelessWidget {
  const ShortFormShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBasicInfoSection(),
          SizedBox(height: 24.h),
          _buildVideoSection(),
          SizedBox(height: 24.h),
          _buildThumbnailSection(),
          SizedBox(height: 24.h),
          _buildProductLinkSection(),
          SizedBox(height: 32.h),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          ShimmerWidget(
            width: 4.w,
            height: 24.h,
            borderRadius: BorderRadius.circular(2.r),
          ),
          SizedBox(width: 8.w),
          ShimmerWidget(
            width: 120.w,
            height: 20.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ShimmerWidget(
                    width: double.infinity,
                    height: 56.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: ShimmerWidget(
                    width: double.infinity,
                    height: 56.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 100.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 100.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(),
            ShimmerWidget(
              width: double.infinity,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 100.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 300.h,
              borderRadius: BorderRadius.circular(8.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 56.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(),
            ShimmerWidget(
              width: double.infinity,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 100.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 200.h,
              borderRadius: BorderRadius.circular(8.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 56.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductLinkSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(),
            ShimmerWidget(
              width: double.infinity,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            ShimmerWidget(
              width: double.infinity,
              height: 56.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ShimmerWidget(
          width: 100.w,
          height: 48.h,
          borderRadius: BorderRadius.circular(8.r),
        ),
        SizedBox(width: 16.w),
        ShimmerWidget(
          width: 150.w,
          height: 48.h,
          borderRadius: BorderRadius.circular(8.r),
        ),
      ],
    );
  }
}