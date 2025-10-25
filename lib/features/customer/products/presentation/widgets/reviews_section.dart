import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_state.dart';
import '../bloc/product_detail/product_detail_bloc.dart';
import '../bloc/product_detail/product_detail_state.dart';
import 'rating_summary.dart';
import 'review_item.dart';
import 'add_review_bottom_sheet.dart';

class ReviewsSection extends StatelessWidget {
  const ReviewsSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;

    return BlocBuilder<ProductDetailBloc, ProductDetailState>(
      builder: (context, productState) {
        if (productState.product == null) return const SizedBox.shrink();

        final productId = productState.product!.id;

        return BlocBuilder<CustomerDataBloc, CustomerDataState>(
          builder: (context, customerDataState) {
            // Get reviews from CustomerDataBloc
            final productReviews = customerDataState.productReviews[productId];
            final hasReviews = productReviews != null && productReviews.reviews.isNotEmpty;

            // Get canReview from CustomerDataBloc (instant access!)
            final canUserReview = customerDataState.canReviewProduct[productId] ?? false;

            // CONDITION: Only show if there are reviews OR user can review
            if (!hasReviews && !canUserReview) {
              return const SizedBox.shrink();
            }

            return Container(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Write Review Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ratings & Reviews',
                        style: AppTextStyles.h5.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Show button immediately if canUserReview is true
                      if (isLoggedIn && canUserReview)
                        TextButton.icon(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => BlocProvider.value(
                                value: context.read<ProductDetailBloc>(),
                                child: const AddReviewBottomSheet(),
                              ),
                            );
                          },
                          icon: Icon(Icons.edit, size: 18.sp),
                          label: const Text('Write Review'),
                          style: TextButton.styleFrom(
                            foregroundColor: colors.primary,
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // Rating Summary - Only show if reviews exist
                  if (hasReviews && productReviews!.stats.count > 0)
                    RatingSummary(stats: productReviews.stats),

                  if (hasReviews && productReviews!.stats.count > 0)
                    SizedBox(height: 20.h),

                  // Reviews List or Empty State
                  if (hasReviews)
                    _buildReviewsList(
                      productReviews!.reviews,
                      colors,
                      l10n,
                    )
                  else if (canUserReview)
                    _buildEmptyStateForBuyer(
                      colors,
                      l10n,
                      context,
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyStateForBuyer(
      colors,
      AppLocalizations l10n,
      BuildContext context,
      ) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.h),
        child: Column(
          children: [
            Icon(
              Icons.rate_review_outlined,
              size: 64.sp,
              color: colors.textSecondary.withOpacity(0.5),
            ),
            SizedBox(height: 16.h),
            Text(
              'No reviews yet',
              style: AppTextStyles.h6.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Be the first to review this product',
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => BlocProvider.value(
                    value: context.read<ProductDetailBloc>(),
                    child: const AddReviewBottomSheet(),
                  ),
                );
              },
              icon: const Icon(Icons.edit),
              label: const Text('Write Review'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 12.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsList(
      List reviews,
      colors,
      AppLocalizations l10n,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Reviews (${reviews.length})',
          style: AppTextStyles.bodyLarge.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        ...reviews.take(10).map(
              (review) => ReviewItem(review: review),
        ),
        if (reviews.length > 10)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Center(
              child: TextButton(
                onPressed: () {
                  // Navigate to all reviews screen (implement later)
                },
                child: Text(
                  'View all ${reviews.length} reviews',
                  style: TextStyle(color: colors.primary),
                ),
              ),
            ),
          ),
      ],
    );
  }
}