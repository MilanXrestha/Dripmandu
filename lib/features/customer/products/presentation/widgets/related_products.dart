// Simplified RelatedProducts Widget
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../home/domain/usecases/customer_product_usecases.dart';
import 'product_card.dart';

class RelatedProducts extends StatefulWidget {
  final String categoryId;
  final String currentProductId;

  const RelatedProducts({
    super.key,
    required this.categoryId,
    required this.currentProductId,
  });

  @override
  State<RelatedProducts> createState() => _RelatedProductsState();
}

class _RelatedProductsState extends State<RelatedProducts> {
  bool _isLoading = true;
  bool _hasError = false;
  List<ProductEntity> _relatedProducts = [];

  @override
  void initState() {
    super.initState();
    _loadRelatedProducts();
  }

  Future<void> _loadRelatedProducts() async {
    try {
      // Get the product use cases
      final productUseCases = di.sl<CustomerProductUseCases>();

      // Load products for this category directly
      final categoryProducts = await productUseCases.getProductsByCategory(widget.categoryId);

      // Filter out the current product and ensure correct category
      final filteredProducts = categoryProducts
          .where((p) => p.id != widget.currentProductId && p.categoryId == widget.categoryId)
          .toList();

      // Only update state if widget is still mounted
      if (mounted) {
        setState(() {
          _relatedProducts = filteredProducts;
          _isLoading = false;
        });
      }
    } catch (e) {
      
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // If still loading
    if (_isLoading) {
      return Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            Text(
              l10n.relatedProducts,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
        ),
      );
    }

    // If error or no products found, don't show anything
    if (_hasError || _relatedProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    // Take at most 10 related products
    final displayProducts = _relatedProducts.take(10).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Text(
            l10n.relatedProducts,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: context.colors.textPrimary,
            ),
          ),
        ),
        SizedBox(
          height: 240.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: displayProducts.length,
            itemBuilder: (context, index) {
              final product = displayProducts[index];
              return Container(
                width: 150.w,
                margin: EdgeInsets.only(right: 12.w),
                child: ProductCard(
                  product: product,
                  onTap: () {
                    // Navigate to product detail when clicked
                    context.push('/product/${product.id}', extra: {
                      'product': product,
                    });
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