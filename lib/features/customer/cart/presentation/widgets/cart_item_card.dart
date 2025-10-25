import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/assets.gen.dart';
import '../../data/models/cart_display_item.dart';

class CartItemCard extends StatelessWidget {
  final CartDisplayItem item;
  final VoidCallback onTap;
  final Function(int) onQuantityChanged;
  final VoidCallback onRemove;
  final bool isNepali;

  const CartItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onQuantityChanged,
    required this.onRemove,
    this.isNepali = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final locale = isNepali ? 'ne' : 'en';

    // Display correct name from product entity
    final productName = isNepali ? item.nameNp : item.nameEn;

    return Container(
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
          // ONLY Image is tappable now
          GestureDetector(
            onTap: onTap,
            child: Stack(
              children: [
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

                // Discount Badge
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
          ),

          SizedBox(width: 12.w),

          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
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

                SizedBox(height: 4.h),

                // Variant Info
                if (item.size != null || item.color != null)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Wrap(
                      spacing: 6.w,
                      runSpacing: 4.h,
                      children: [
                        if (item.size != null)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? Colors.white.withOpacity(0.1)
                                  : Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(4.r),
                              border: Border.all(
                                color: isDarkMode
                                    ? Colors.white.withOpacity(0.2)
                                    : Colors.black.withOpacity(0.1),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              isNepali
                                  ? 'साइज: ${item.size}'
                                  : 'Size: ${item.size}',
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: context.colors.textPrimary,
                                fontWeight: FontWeight.w600,
                                height: 1,
                              ),
                            ),
                          ),
                        if (item.color != null)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? Colors.white.withOpacity(0.1)
                                  : Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(4.r),
                              border: Border.all(
                                color: isDarkMode
                                    ? Colors.white.withOpacity(0.2)
                                    : Colors.black.withOpacity(0.1),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              isNepali
                                  ? 'रंग: ${item.color}'
                                  : 'Color: ${item.color}',
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: context.colors.textPrimary,
                                fontWeight: FontWeight.w600,
                                height: 1,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                // Price Section
                Row(
                  children: [
                    Text(
                      NumberFormatUtils.formatCurrency(item.unitPrice, locale),
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: context.colors.textPrimary,
                        height: 1,
                      ),
                    ),
                    if (item.hasDiscount) ...[
                      SizedBox(width: 8.w),
                      Text(
                        NumberFormatUtils.formatCurrency(item.price, locale),
                        style: TextStyle(
                          fontSize: 12.sp,
                          decoration: TextDecoration.lineThrough,
                          color: context.colors.textSecondary,
                          height: 1,
                        ),
                      ),
                    ],
                  ],
                ),

                SizedBox(height: 12.h),

                // Quantity Selector & Remove Button
                Row(
                  children: [
                    // ENHANCED Quantity Selector - Entire sides are clickable
                    Container(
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // LEFT SIDE - Decrease (Entire Area Clickable)
                          InkWell(
                            onTap: item.quantity > 1
                                ? () => onQuantityChanged(item.quantity - 1)
                                : null,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(8.r),
                              bottomLeft: Radius.circular(8.r),
                            ),
                            child: Container(
                              width: 42.w, // Wider tap area
                              height: 38.h, // Taller tap area
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.remove,
                                size: 18.r,
                                color: item.quantity > 1
                                    ? context.colors.textPrimary
                                    : context.colors.textSecondary,
                              ),
                            ),
                          ),

                          // Quantity Display
                          Container(
                            width: 40.w, // Slightly wider
                            alignment: Alignment.center,
                            child: Text(
                              NumberFormatUtils.formatNumber(
                                  item.quantity, locale),
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                                color: context.colors.textPrimary,
                                height: 1,
                              ),
                            ),
                          ),

                          // RIGHT SIDE - Increase (Entire Area Clickable)
                          InkWell(
                            onTap: () => onQuantityChanged(item.quantity + 1),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(8.r),
                              bottomRight: Radius.circular(8.r),
                            ),
                            child: Container(
                              width: 42.w, // Wider tap area
                              height: 38.h, // Taller tap area
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.add,
                                size: 18.r,
                                color: context.colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Remove Button
                    InkWell(
                      onTap: onRemove,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Container(
                        width: 42.w, // Wider
                        height: 38.h, // Taller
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
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          Assets.icons.svg.icDelete.path,
                          width: 22.r,
                          height: 22.r,
                          colorFilter: ColorFilter.mode(
                            context.colors.error,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 8.h),

                // Total Price
                Text(
                  '${isNepali ? 'कुल' : 'Total'}: ${NumberFormatUtils.formatCurrency(item.totalPrice, locale)}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: context.colors.textSecondary,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}