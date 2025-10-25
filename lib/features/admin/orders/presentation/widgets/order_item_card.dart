import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick_cart/core/resources/app_colors.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import 'package:quick_cart/core/resources/app_text_styles.dart';
import '../../domain/entities/order_entity.dart';

class OrderItemCard extends StatelessWidget {
  final OrderItemEntity item;
  final bool showBorder;

  const OrderItemCard({
    Key? key,
    required this.item,
    this.showBorder = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: showBorder
          ? BoxDecoration(
        gradient: LinearGradient(
          colors: [
            isDarkMode
                ? colors.primary.withAlpha(15)
                : colors.primary.withAlpha(20),
            isDarkMode
                ? colors.surface.withAlpha(50)
                : Colors.white.withAlpha(200),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: colors.primary.withAlpha(76),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ENHANCED: Product Image with better styling
          _buildProductImage(context, colors, isDarkMode),
          SizedBox(width: 16.w),

          // ENHANCED: Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                Text(
                  item.productName,
                  style: AppTextStyles.h6.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 12.h),

                // Variants (Size & Color)
                if (item.size.isNotEmpty || item.color.isNotEmpty)
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      if (item.size.isNotEmpty)
                        _buildVariantChip(
                          context,
                          Icons.straighten_rounded,
                          'Size: ${item.size}',
                          colors,
                          isDarkMode,
                        ),
                      if (item.color.isNotEmpty)
                        _buildVariantChip(
                          context,
                          Icons.palette_rounded,
                          'Color: ${item.color}',
                          colors,
                          isDarkMode,
                        ),
                    ],
                  ),
                if (item.size.isNotEmpty || item.color.isNotEmpty)
                  SizedBox(height: 12.h),

                // Quantity & Unit Price
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withAlpha(76),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_cart_rounded,
                            size: 14.sp,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'Qty: ${item.quantity}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? colors.surface
                              : Colors.grey.withAlpha(51),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: isDarkMode
                                ? colors.textSecondary.withAlpha(76)
                                : Colors.grey.withAlpha(100),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.attach_money_rounded,
                              size: 14.sp,
                              color: colors.textSecondary,
                            ),
                            SizedBox(width: 4.w),
                            Flexible(
                              child: Text(
                                '${item.unitPrice.toStringAsFixed(2)} each',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                // Total Price
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.primary.withAlpha(38),
                        colors.primary.withAlpha(51),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: colors.primary.withAlpha(100),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.payments_rounded,
                        size: 18.sp,
                        color: colors.primary,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Total: ',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Rs. ${item.totalPrice.toStringAsFixed(2)}',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                          fontSize: 16.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantChip(
      BuildContext context,
      IconData icon,
      String text,
      AppColors colors,
      bool isDarkMode,
      ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: isDarkMode
            ? colors.surface
            : Colors.grey.withAlpha(51),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: colors.textSecondary.withAlpha(100),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14.sp,
            color: colors.textSecondary,
          ),
          SizedBox(width: 6.w),
          Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(
      BuildContext context,
      AppColors colors,
      bool isDarkMode,
      ) {
    return Hero(
      tag: 'order_item_${item.id}',
      child: Container(
        width: 120.w,
        height: 120.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: LinearGradient(
            colors: [
              colors.primary.withAlpha(25),
              colors.primary.withAlpha(10),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: colors.primary.withAlpha(100),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withAlpha(38),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.r),
          child: item.imageUrl.isNotEmpty
              ? Image.network(
            item.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              
              return _buildPlaceholder(colors, isDarkMode);
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return _buildPlaceholder(colors, isDarkMode, loading: true);
            },
          )
              : _buildPlaceholder(colors, isDarkMode),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(
      AppColors colors,
      bool isDarkMode, {
        bool loading = false,
      }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            isDarkMode ? colors.surface : Colors.grey[200]!,
            isDarkMode ? colors.surface.withAlpha(200) : Colors.grey[100]!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: loading
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 28.w,
              height: 28.w,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Loading...',
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
                fontSize: 10.sp,
              ),
            ),
          ],
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 40.sp,
              color: colors.textSecondary.withAlpha(128),
            ),
            SizedBox(height: 6.h),
            Text(
              'No Image',
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary.withAlpha(180),
                fontSize: 10.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}