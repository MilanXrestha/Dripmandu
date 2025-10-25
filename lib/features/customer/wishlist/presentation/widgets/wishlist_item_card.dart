import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../data/models/wishlist_display_item.dart';

/// Individual wishlist item card component
/// Displays product image, name, price, discount badge, and remove button
/// Supports multilingual content (English/Nepali)
class WishlistItemCard extends StatelessWidget {
  final WishlistDisplayItem item;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final bool isNepali;

  const WishlistItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onRemove,
    this.isNepali = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final locale = isNepali ? 'ne' : 'en';

    // Select appropriate product name based on language
    final productName = isNepali ? item.nameNp : item.nameEn;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: context.colors.textSecondary.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image with optional discount badge overlay
            Stack(
              children: [
                // Product image container
                Container(
                  width: 100.w,
                  height: 100.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.05)
                        : Colors.black.withOpacity(0.03),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: item.imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: item.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            context.colors.textPrimary,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Icon(
                        Icons.image_not_supported_outlined,
                        size: 32.r,
                        color: context.colors.textSecondary,
                      ),
                    )
                        : Icon(
                      Icons.image_not_supported_outlined,
                      size: 32.r,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),

                // Discount percentage badge - only shown when discount is active
                if (item.hasDiscount)
                  Positioned(
                    top: 6.r,
                    left: 6.r,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.white : Colors.black,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        '-${NumberFormatUtils.formatNumber(item.discountPercentage, locale)}%',
                        style: TextStyle(
                          color: isDarkMode ? Colors.black : Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            SizedBox(width: 12.w),

            // Product details section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product name with multilingual support
                  Text(
                    productName,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textPrimary,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: 8.h),

                  // Price display with optional strikethrough original price
                  Row(
                    children: [
                      // Current/Display price
                      Text(
                        NumberFormatUtils.formatCurrency(item.displayPrice, locale),
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: context.colors.textPrimary,
                          height: 1,
                        ),
                      ),

                      // Original price with strikethrough - shown only when discounted
                      if (item.hasDiscount) ...[
                        SizedBox(width: 8.w),
                        Text(
                          NumberFormatUtils.formatCurrency(item.price, locale),
                          style: TextStyle(
                            fontSize: 13.sp,
                            decoration: TextDecoration.lineThrough,
                            color: context.colors.textSecondary,
                            height: 1,
                          ),
                        ),
                      ],
                    ],
                  ),

                  SizedBox(height: 8.h),

                  // Stock availability indicator
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.2)
                            : Colors.black.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Status indicator dot
                        Container(
                          width: 6.r,
                          height: 6.r,
                          decoration: BoxDecoration(
                            color: isDarkMode ? Colors.white : Colors.black,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          isNepali ? 'स्टकमा छ' : 'In Stock',
                          style: TextStyle(
                            color: context.colors.textPrimary,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 8.w),

            // Remove from wishlist button
            GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.05)
                      : Colors.black.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.1)
                        : Colors.black.withOpacity(0.06),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 18.r,
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}