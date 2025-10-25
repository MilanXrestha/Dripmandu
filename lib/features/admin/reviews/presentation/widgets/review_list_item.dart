import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/review_entity.dart';
import 'rating_stars.dart';

class ReviewListItem extends StatelessWidget {
  final ReviewEntity review;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ReviewListItem({
    Key? key,
    required this.review,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final createdDate = DateTime.tryParse(review.createdAt);
    final formattedDate = createdDate != null
        ? dateFormat.format(createdDate)
        : review.createdAt;

    // Determine which comment to display
    final displayComment = review.commentEn.isNotEmpty
        ? review.commentEn
        : review.commentNp;
    final hasComment = displayComment.isNotEmpty;

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20.r,
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Icon(
                      Icons.person,
                      size: 20.sp,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                review.userName,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete,
                                color: Colors.red[400],
                                size: 20.sp,
                              ),
                              onPressed: onDelete,
                              padding: EdgeInsets.zero,
                              constraints: BoxConstraints(
                                minHeight: 24.h,
                                minWidth: 24.w,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            RatingStars(rating: review.rating),
                            SizedBox(width: 8.w),
                            Text(
                              formattedDate,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // IMPROVED: Better comment display with styling
              if (hasComment) ...[
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: Colors.grey[200]!,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.format_quote,
                        size: 16.sp,
                        color: Colors.grey[500],
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          displayComment,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[800],
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 8.h),
              Row(
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 14.sp,
                    color: Colors.grey[600],
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Text(
                      'Product ID: ${review.productId}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}