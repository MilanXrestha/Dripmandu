import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../categories/presentation/widgets/category_shimmer.dart';

/// A shimmer loading placeholder for the banner form.
///
/// This widget displays animated shimmer effects in the shape of the banner form
/// while data is loading, providing visual feedback to the user.
class BannerFormShimmer extends StatelessWidget {
  const BannerFormShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Basic information section shimmer
          _buildBasicInfoSection(),
          SizedBox(height: 24.h),
          // Image section shimmer
          _buildImageSection(),
          SizedBox(height: 24.h),
          // Advanced settings section shimmer
          _buildAdvancedSettingsSection(),
          SizedBox(height: 32.h),
          // Action buttons shimmer
          _buildActionButtons(),
        ],
      ),
    );
  }

  /// Builds a shimmer placeholder for section titles.
  Widget _buildSectionTitle() {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          // Shimmer for title icon or indicator
          ShimmerWidget(
            width: 4.w,
            height: 24.h,
            borderRadius: BorderRadius.circular(2.r),
          ),
          SizedBox(width: 8.w),
          // Shimmer for title text
          ShimmerWidget(
            width: 120.w,
            height: 20.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ],
      ),
    );
  }

  /// Builds the shimmer effect for the basic information section.
  Widget _buildBasicInfoSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title shimmer
            _buildSectionTitle(),
            // Shimmer for two input fields in a row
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
            // Shimmer for another row of input fields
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
            // Shimmer for a single full-width input field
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

  /// Builds the shimmer effect for the image upload section.
  Widget _buildImageSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title shimmer
            _buildSectionTitle(),
            // Shimmer for image upload label
            ShimmerWidget(
              width: double.infinity,
              height: 20.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            // Shimmer for image upload button or preview
            ShimmerWidget(
              width: double.infinity,
              height: 100.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 16.h),
            // Shimmer for image preview area
            ShimmerWidget(
              width: double.infinity,
              height: 200.h,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the shimmer effect for the advanced settings section.
  Widget _buildAdvancedSettingsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title shimmer
            _buildSectionTitle(),
            // Shimmer for two input fields in a row
            Row(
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
          ],
        ),
      ),
    );
  }

  /// Builds the shimmer effect for the action buttons.
  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Shimmer for cancel button
        ShimmerWidget(
          width: 100.w,
          height: 48.h,
          borderRadius: BorderRadius.circular(8.r),
        ),
        SizedBox(width: 16.w),
        // Shimmer for submit button
        ShimmerWidget(
          width: 150.w,
          height: 48.h,
          borderRadius: BorderRadius.circular(8.r),
        ),
      ],
    );
  }
}
