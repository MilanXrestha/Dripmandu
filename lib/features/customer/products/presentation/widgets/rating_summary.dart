import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../admin/reviews/domain/entities/review_entity.dart';

class RatingSummary extends StatelessWidget {
  final ReviewStatisticsEntity stats;

  const RatingSummary({
    Key? key,
    required this.stats,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.all(16.w), // Reduced from 20.w
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: colors.textSecondary.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start, // Changed to start
            children: [
              // Average Rating
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Text(
                      stats.average.toStringAsFixed(1),
                      style: AppTextStyles.h1.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 42.sp, // Slightly reduced from 48.sp
                      ),
                    ),
                    SizedBox(height: 6.h), // Reduced from 8.h
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return Icon(
                          index < stats.average.floor()
                              ? Icons.star_rounded
                              : index < stats.average
                              ? Icons.star_half_rounded
                              : Icons.star_outline_rounded,
                          color: Colors.amber,
                          size: 20.sp, // Reduced from 24.sp
                        );
                      }),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${stats.count} ${stats.count == 1 ? 'review' : 'reviews'}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                        fontSize: 11.sp, // Smaller text
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 16.w), // Reduced from 20.w

              // Rating Distribution
              Expanded(
                flex: 3,
                child: Column(
                  children: List.generate(5, (index) {
                    final rating = (5 - index).toString();
                    final count = stats.distribution[rating] ?? 0;
                    final percentage = stats.count > 0 ? count / stats.count : 0.0;

                    return Padding(
                      padding: EdgeInsets.only(bottom: 5.h), // Reduced from 6.h
                      child: Row(
                        children: [
                          // Star rating number
                          SizedBox(
                            width: 12.w, // Fixed width for alignment
                            child: Text(
                              rating,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary,
                                fontSize: 11.sp, // Smaller
                              ),
                            ),
                          ),
                          SizedBox(width: 3.w), // Reduced from 4.w
                          Icon(
                            Icons.star,
                            size: 12.sp, // Reduced from 14.sp
                            color: Colors.amber,
                          ),
                          SizedBox(width: 6.w), // Reduced from 8.w

                          // Progress bar
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3.r),
                              child: LinearProgressIndicator(
                                value: percentage,
                                backgroundColor: colors.textSecondary.withOpacity(0.1),
                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                                minHeight: 5.h, // Reduced from 6.h
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w), // Reduced from 8.w

                          // Count
                          SizedBox(
                            width: 24.w, // Reduced from 30.w
                            child: Text(
                              count.toString(),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary,
                                fontSize: 11.sp, // Smaller
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}