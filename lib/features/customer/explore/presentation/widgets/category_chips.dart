import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/categories/domain/entities/category_entity.dart';

class CategoryChips extends StatelessWidget {
  final List<CategoryEntity> categories;
  final String? selectedCategoryId;
  final Function(String?) onCategorySelected;

  const CategoryChips({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    return SizedBox(
      height: 45.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        children: [
          // "All" chip
          _buildChip(
            context,
            label: l10n.all,
            isSelected: selectedCategoryId == null,
            onTap: () => onCategorySelected(null),
          ),

          SizedBox(width: 8.w),

          // Category chips
          ...categories.map((category) {
            final categoryName = isNepali ? category.nameNp : category.nameEn;
            return Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: _buildChip(
                context,
                label: categoryName,
                isSelected: selectedCategoryId == category.id,
                onTap: () => onCategorySelected(category.id),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildChip(
      BuildContext context, {
        required String label,
        required bool isSelected,
        required VoidCallback onTap,
      }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          // INVERTED COLORS
          color: isSelected
              ? (isDarkMode ? Colors.white : Colors.black)
              : context.colors.surface,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: isSelected
                ? (isDarkMode ? Colors.white : Colors.black)
                : context.colors.textSecondary.withOpacity(0.2),
            width: 1.5,
          ),
          // NO SHADOW when selected
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              // INVERTED TEXT
              color: isSelected
                  ? (isDarkMode ? Colors.black : Colors.white)
                  : context.colors.textPrimary,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}