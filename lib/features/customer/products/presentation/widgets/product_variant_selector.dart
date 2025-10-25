import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';

class ProductVariantSelector extends StatelessWidget {
  final ProductEntity product;
  final String? selectedSize;
  final String? selectedColor;
  final Function(String) onSizeSelected;
  final Function(String) onColorSelected;

  const ProductVariantSelector({
    super.key,
    required this.product,
    this.selectedSize,
    this.selectedColor,
    required this.onSizeSelected,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final sizes = product.variants
        .where((v) => v.size != null && v.size!.isNotEmpty)
        .map((v) => v.size!)
        .toSet()
        .toList();

    final colorVariants = product.variants
        .where((v) => v.color != null && v.color!.isNotEmpty)
        .map((v) => v.color!)
        .toSet()
        .toList();

    if (sizes.isEmpty && colorVariants.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Size Selector
          if (sizes.isNotEmpty) ...[
            Text(
              l10n.selectSize,
              style: AppTextStyles.h6.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: sizes.map((size) {
                final isSelected = selectedSize == size;
                final variant = product.variants.firstWhere(
                      (v) => v.size == size,
                  orElse: () => ProductVariantEntity.empty(),
                );
                final isAvailable = variant.stockQuantity > 0;

                return GestureDetector(
                  onTap: isAvailable ? () => onSizeSelected(size) : null,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colors.primary
                          : isAvailable
                          ? colors.surface
                          : colors.textSecondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: isSelected
                            ? colors.primary
                            : isAvailable
                            ? colors.textSecondary.withOpacity(0.3)
                            : colors.textSecondary.withOpacity(0.2),
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                        BoxShadow(
                          color: colors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                          : null,
                    ),
                    child: Text(
                      size,
                      style: AppTextStyles.bodyMedium.copyWith(
                        // FIX: Proper text color for selected state
                        color: isSelected
                            ? (isDarkMode ? Colors.black : Colors.white)
                            : isAvailable
                            ? colors.textPrimary
                            : colors.textSecondary.withOpacity(0.5),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 16.h),
          ],

          // Color Selector
          if (colorVariants.isNotEmpty) ...[
            Text(
              l10n.selectColor,
              style: AppTextStyles.h6.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 12.w,
              runSpacing: 12.h,
              children: colorVariants.map((color) {
                final isSelected = selectedColor == color;
                final variant = product.variants.firstWhere(
                      (v) => v.color == color,
                  orElse: () => ProductVariantEntity.empty(),
                );
                final isAvailable = variant.stockQuantity > 0;

                return GestureDetector(
                  onTap: isAvailable ? () => onColorSelected(color) : null,
                  child: Container(
                    padding: EdgeInsets.all(4.r),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? colors.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        color: _getColorFromName(color),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.textSecondary.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: !isAvailable
                          ? Icon(
                        Icons.close,
                        size: 20.r,
                        color: Colors.white,
                      )
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Color _getColorFromName(String colorName) {
    final colorMap = {
      'red': Colors.red,
      'blue': Colors.blue,
      'green': Colors.green,
      'yellow': Colors.yellow,
      'black': Colors.black,
      'white': Colors.white,
      'pink': Colors.pink,
      'purple': Colors.purple,
      'orange': Colors.orange,
      'brown': Colors.brown,
      'grey': Colors.grey,
      'gray': Colors.grey,
    };

    return colorMap[colorName.toLowerCase()] ?? Colors.grey;
  }
}