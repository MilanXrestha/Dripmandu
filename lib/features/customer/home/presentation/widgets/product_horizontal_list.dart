import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../products/presentation/widgets/product_card.dart';

class ProductHorizontalList extends StatelessWidget {
  final String title;
  final String section;
  final List<ProductEntity> products;
  final Function(String productId, String productName, String section)? onProductTapped;
  final Function(String section)? onSeeAllTapped;

  const ProductHorizontalList({
    super.key,
    required this.title,
    required this.section,
    required this.products,
    this.onProductTapped,
    this.onSeeAllTapped,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    if (products.isEmpty) {
      return SizedBox(
        height: 200.h,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 32.r,
                color: Colors.grey.shade400,
              ),
              SizedBox(height: 8.h),
              Text(
                l10n.noProductsAvailable,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isFeaturedSection = section.toLowerCase() == 'featured';

    return Column(
      children: [
        // Section header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  onSeeAllTapped?.call(section);
                  context.push('/products/$section');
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

        // Product list
        SizedBox(
          height: 275.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              final productName = isNepali ? product.nameNp : product.nameEn;

              return Container(
                width: 170.w,
                margin: EdgeInsets.only(right: 12.w),
                child: ProductCard(
                  product: product,
                  showFreeShipping: isFeaturedSection,
                  onTap: () {
                    onProductTapped?.call(product.id, productName, section);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}