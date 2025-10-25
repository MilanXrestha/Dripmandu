import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../generated/app_localizations.dart';
import '../bloc/product_detail/product_detail_bloc.dart';
import '../bloc/product_detail/product_detail_event.dart';
import '../bloc/product_detail/product_detail_state.dart';

class AddReviewBottomSheet extends StatefulWidget {
  const AddReviewBottomSheet({Key? key}) : super(key: key);

  @override
  State<AddReviewBottomSheet> createState() => _AddReviewBottomSheetState();
}

class _AddReviewBottomSheetState extends State<AddReviewBottomSheet> {
  int _rating = 5;
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<ProductDetailBloc, ProductDetailState>(
      listenWhen: (previous, current) {
        return previous.submitReviewStatus != current.submitReviewStatus;
      },
      listener: (context, state) {
        if (state.submitReviewStatus == SubmitReviewStatus.success) {
          if (!_isSubmitting) return;

          _isSubmitting = false;

          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }

          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.reviewErrorMessage),
                  backgroundColor: colors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  margin: EdgeInsets.all(16.w),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          });
        } else if (state.submitReviewStatus == SubmitReviewStatus.error) {
          _isSubmitting = false;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.reviewErrorMessage),
              backgroundColor: colors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              margin: EdgeInsets.all(16.w),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.submitReviewStatus == SubmitReviewStatus.submitting;

        return WillPopScope(
          onWillPop: () async => !isLoading,
          child: Container(
            padding: EdgeInsets.only(
              left: 20.w,
              right: 20.w,
              top: 20.h,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
            ),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Write Review',
                        style: AppTextStyles.h5.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: isLoading
                            ? null
                            : () {
                          if (Navigator.canPop(context)) {
                            Navigator.of(context).pop();
                          }
                        },
                        icon: Icon(Icons.close, color: colors.textSecondary),
                      ),
                    ],
                  ),

                  SizedBox(height: 24.h),

                  // Rating Selection
                  Text(
                    'Rating',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starRating = index + 1;
                      return GestureDetector(
                        onTap: isLoading
                            ? null
                            : () {
                          setState(() {
                            _rating = starRating;
                          });
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Icon(
                            starRating <= _rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 40.sp,
                            color: starRating <= _rating
                                ? Colors.amber
                                : colors.textSecondary.withOpacity(0.3),
                          ),
                        ),
                      );
                    }),
                  ),

                  SizedBox(height: 24.h),

                  // Comment
                  Text(
                    'Comment',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: _commentController,
                    enabled: !isLoading,
                    maxLines: 5,
                    maxLength: 500,
                    decoration: InputDecoration(
                      hintText: 'Share your experience with this product...',
                      hintStyle: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textSecondary.withOpacity(0.5),
                      ),
                      filled: true,
                      fillColor: colors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: colors.textSecondary.withOpacity(0.1),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: colors.textSecondary.withOpacity(0.1),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: colors.primary,
                          width: 2,
                        ),
                      ),
                      counterText: '',
                    ),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: ElevatedButton(
                      onPressed: (isLoading ||
                          _commentController.text.trim().isEmpty)
                          ? null
                          : () {
                        if (_isSubmitting) return;

                        setState(() {
                          _isSubmitting = true;
                        });

                        context.read<ProductDetailBloc>().add(
                          ProductDetailSubmitReviewEvent(
                            rating: _rating,
                            comment: _commentController.text.trim(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                        colors.textSecondary.withOpacity(0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      child: isLoading
                          ? SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                          : Text(
                        'Submit Review',
                        style: AppTextStyles.buttonLarge,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}