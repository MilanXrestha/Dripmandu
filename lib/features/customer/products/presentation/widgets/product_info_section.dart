import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';

class ProductInfoSection extends StatelessWidget {
  final ProductEntity product;
  final double currentPrice;
  final bool isNepali;
  final int quantity;
  final int availableStock;
  final Function(int) onQuantityChanged;

  const ProductInfoSection({
    super.key,
    required this.product,
    required this.currentPrice,
    required this.isNepali,
    required this.quantity,
    required this.availableStock,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final locale = isNepali ? 'ne' : 'en';

    final productName = isNepali ? product.nameNp : product.nameEn;
    final categoryName = isNepali
        ? (product.categoryNameNp ?? product.categoryNameEn)
        : product.categoryNameEn;

    final hasDiscount = product.discountPrice != null &&
        product.discountPrice! > 0 &&
        product.discountPrice! < product.price;

    final discountPercentage = hasDiscount
        ? ((product.price - product.discountPrice!) / product.price * 100)
        .round()
        : 0;

    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Badge
          if (categoryName != null && categoryName.isNotEmpty)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: colors.primary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                categoryName.toUpperCase(),
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),

          SizedBox(height: 12.h),

          // Product Name
          Text(
            productName,
            style: AppTextStyles.h3.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),

          SizedBox(height: 16.h),

          // Price and Quantity Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Price Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Current Price
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          NumberFormatUtils.formatCurrency(
                              currentPrice, locale),
                          style: AppTextStyles.h2.copyWith(
                            color: hasDiscount
                                ? Colors.red.shade600
                                : colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (hasDiscount) ...[
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(
                                color: Colors.red.shade200,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              // Use Nepali numbers for discount percentage
                              isNepali
                                  ? '-${NumberFormatUtils.formatNumber(discountPercentage, locale)}%'
                                  : '-$discountPercentage%',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: Colors.red.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    // Original Price
                    if (hasDiscount) ...[
                      SizedBox(height: 4.h),
                      Text(
                        NumberFormatUtils.formatCurrency(
                            product.price, locale),
                        style: AppTextStyles.bodyMedium.copyWith(
                          decoration: TextDecoration.lineThrough,
                          decorationColor: colors.textSecondary,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Quantity Selector
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: colors.textSecondary.withOpacity(0.2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Minus
                    InkWell(
                      onTap: quantity > 1
                          ? () => onQuantityChanged(quantity - 1)
                          : null,
                      borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(12.r)),
                      child: Container(
                        padding: EdgeInsets.all(10.r),
                        child: Icon(
                          Icons.remove,
                          size: 18.r,
                          color: quantity > 1
                              ? colors.textPrimary
                              : colors.textSecondary.withOpacity(0.3),
                        ),
                      ),
                    ),
                    // Quantity (with Nepali numbers)
                    Container(
                      width: 40.w,
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      decoration: BoxDecoration(
                        border: Border.symmetric(
                          vertical: BorderSide(
                            color: colors.textSecondary.withOpacity(0.2),
                          ),
                        ),
                      ),
                      child: Text(
                        NumberFormatUtils.formatNumber(quantity, locale),
                        style: AppTextStyles.h6.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Plus
                    InkWell(
                      onTap: quantity < availableStock
                          ? () => onQuantityChanged(quantity + 1)
                          : null,
                      borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(12.r)),
                      child: Container(
                        padding: EdgeInsets.all(10.r),
                        child: Icon(
                          Icons.add,
                          size: 18.r,
                          color: quantity < availableStock
                              ? colors.textPrimary
                              : colors.textSecondary.withOpacity(0.3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Stock Status and Product Badges
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              // Stock Status Badge
              _buildStockBadge(l10n, colors, locale),

              // Product Type Badges
              if (product.isNewArrival)
                _buildTagBadge(
                  l10n.newArrival,
                  Colors.green.shade600,
                  Icons.fiber_new,
                ),
              if (product.isFeatured)
                _buildTagBadge(
                  l10n.featured,
                  Colors.blue.shade600,
                  Icons.star,
                ),
              if (product.isTopRated)
                _buildTagBadge(
                  l10n.topRated,
                  Colors.orange.shade600,
                  Icons.trending_up,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStockBadge(AppLocalizations l10n, colors, String locale) {
    late Color bgColor;
    late Color borderColor;
    late Color textColor;
    late Color iconColor;
    late IconData icon;
    late String text;

    if (availableStock <= 0) {
      bgColor = Colors.red.shade50;
      borderColor = Colors.red.shade200;
      textColor = Colors.red.shade700;
      iconColor = Colors.red.shade600;
      icon = Icons.cancel;
      text = l10n.outOfStock;
    } else if (availableStock <= 5) {
      bgColor = Colors.orange.shade50;
      borderColor = Colors.orange.shade200;
      textColor = Colors.orange.shade700;
      iconColor = Colors.orange.shade600;
      icon = Icons.warning_amber;
      // Use Nepali numbers for stock count
      text =
      '${l10n.only} ${NumberFormatUtils.formatNumber(availableStock, locale)} ${l10n.left}';
    } else {
      bgColor = Colors.green.shade50;
      borderColor = Colors.green.shade200;
      textColor = Colors.green.shade700;
      iconColor = Colors.green.shade600;
      icon = Icons.check_circle;
      // Use Nepali numbers for stock count
      text = isNepali
          ? '${NumberFormatUtils.formatNumber(availableStock, locale)} स्टकमा'
          : '${NumberFormatUtils.formatNumber(availableStock, locale)} in stock';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.r, color: iconColor),
          SizedBox(width: 6.w),
          Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagBadge(String label, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.r, color: color),
          SizedBox(width: 6.w),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}