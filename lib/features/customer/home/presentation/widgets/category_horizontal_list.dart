import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/categories/domain/entities/category_entity.dart';

class CategoryHorizontalList extends StatelessWidget {
  final List<CategoryEntity> categories;
  final Function(String categoryId, String categoryName)? onCategoryTapped;
  final VoidCallback? onSeeAllTapped;

  const CategoryHorizontalList({
    super.key,
    required this.categories,
    this.onCategoryTapped,
    this.onSeeAllTapped,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    if (categories.isEmpty) {
      return SizedBox(
        height: 120.h,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.category_outlined,
                size: 32.r,
                color: Colors.grey.shade400,
              ),
              SizedBox(height: 8.h),
              Text(
                l10n.noCategoriesAvailable,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Section header with title and see all button
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.shopByCategories,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  onSeeAllTapped?.call();
                  // Navigate to all categories page
                  context.push('/categories');
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.seeAll,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 12.r,
                      color: context.colors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 12.h),

        // Horizontal category list
        SizedBox(
          height: 165.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return _buildCategoryItem(context, category, isNepali);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(
      BuildContext context,
      CategoryEntity category,
      bool isNepali,
      ) {
    final categoryName = isNepali ? category.nameNp : category.nameEn;

    return Container(
      width: 90.w,
      margin: EdgeInsets.only(right: 12.w),
      child: GestureDetector(
        onTap: () {
          onCategoryTapped?.call(category.id, categoryName);
          // Navigate to category products page
          context.push('/category/${category.id}', extra: {
            'categoryName': categoryName,
            'category': category,
          });
        },
        child: Column(
          children: [
            // Category image container
            Container(
              width: 90.w,
              height: 120.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: context.colors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: category.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                  imageUrl: category.imageUrl,
                  fit: BoxFit.cover,
                  fadeInDuration: const Duration(milliseconds: 150),
                  errorWidget: (context, url, error) {
                    
                    return Container(
                      color: context.colors.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.category,
                        color: context.colors.primary,
                        size: 24.r,
                      ),
                    );
                  },
                )
                    : Container(
                  color: context.colors.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.category,
                    color: context.colors.primary,
                    size: 24.r,
                  ),
                ),
              ),
            ),

            SizedBox(height: 8.h),

            // Category name
            Text(
              categoryName,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: context.colors.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

          ],
        ),
      ),
    );
  }
}