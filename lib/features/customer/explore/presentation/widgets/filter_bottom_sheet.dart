import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../bloc/explore_event.dart';

class FilterBottomSheet extends StatelessWidget {
  final SortOption currentSort;
  final Function(SortOption) onSortSelected;

  const FilterBottomSheet({
    super.key,
    required this.currentSort,
    required this.onSortSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: context.colors.textSecondary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),

          SizedBox(height: 20.h),

          // Title
          Text(
            l10n.sortBy,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: context.colors.textPrimary,
            ),
          ),

          SizedBox(height: 16.h),

          // Sort options
          _buildSortOption(
            context,
            icon: Icons.sort_by_alpha,
            label: l10n.nameAZ,
            sortOption: SortOption.nameAsc,
          ),
          _buildSortOption(
            context,
            icon: Icons.sort_by_alpha,
            label: l10n.nameZA,
            sortOption: SortOption.nameDesc,
          ),
          _buildSortOption(
            context,
            icon: Icons.arrow_upward,
            label: l10n.priceLowToHigh,
            sortOption: SortOption.priceAsc,
          ),
          _buildSortOption(
            context,
            icon: Icons.arrow_downward,
            label: l10n.priceHighToLow,
            sortOption: SortOption.priceDesc,
          ),
          _buildSortOption(
            context,
            icon: Icons.new_releases_outlined,
            label: l10n.newest,
            sortOption: SortOption.newest,
          ),
          _buildSortOption(
            context,
            icon: Icons.star_outline,
            label: l10n.topRated,
            sortOption: SortOption.rating,
          ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _buildSortOption(
      BuildContext context, {
        required IconData icon,
        required String label,
        required SortOption sortOption,
      }) {
    final isSelected = currentSort == sortOption;

    return InkWell(
      onTap: () {
        onSortSelected(sortOption);
        Navigator.pop(context);
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22.r,
              color: isSelected
                  ? context.colors.primary
                  : context.colors.textSecondary,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected
                      ? context.colors.primary
                      : context.colors.textPrimary,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                size: 20.r,
                color: context.colors.primary,
              ),
          ],
        ),
      ),
    );
  }
}