import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../wishlist/presentation/bloc/wishlist_bloc.dart';
import '../../../wishlist/presentation/bloc/wishlist_event.dart';
import '../../../wishlist/presentation/bloc/wishlist_state.dart';

class ProductCard extends StatelessWidget {
  final ProductEntity product;
  final VoidCallback? onTap;
  final bool showFreeShipping;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.showFreeShipping = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final isNepali = locale == 'ne';

    final productName = isNepali ? product.nameNp : product.nameEn;
    final categoryName = isNepali
        ? (product.categoryNameNp ?? product.categoryNameEn ?? '')
        : (product.categoryNameEn ?? '');

    final primaryImage = product.images.isNotEmpty
        ? product.images
        .firstWhere(
          (img) => img.isPrimary,
      orElse: () => product.images.first,
    )
        .imageUrl
        : '';

    final hasDiscount = product.discountPrice != null &&
        product.discountPrice! > 0 &&
        product.discountPrice! < product.price;

    final displayPrice = hasDiscount ? product.discountPrice! : product.price;
    final discountPercentage = hasDiscount
        ? ((product.price - product.discountPrice!) / product.price * 100).round()
        : 0;

    final hasReviews = product.reviewCount > 0;
    final rating = product.averageRating;

    return GestureDetector(
      onTap: () {
        onTap?.call();
        context.push('/product/${product.id}', extra: {'product': product});
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          color: context.colors.surface,
          border: Border.all(
            color: context.colors.textSecondary.withOpacity(0.08),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ========================================
            // PRODUCT IMAGE (65% of card - BIGGER!)
            // ========================================
            Expanded(
              flex: 65,
              child: Stack(
                children: [
                  // Main Image
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16.r),
                      ),
                      color: context.colors.surface,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16.r),
                      ),
                      child: primaryImage.isNotEmpty
                          ? CachedNetworkImage(
                        imageUrl: primaryImage,
                        fit: BoxFit.cover,
                        fadeInDuration: const Duration(milliseconds: 150),
                        errorWidget: (context, url, error) => Container(
                          color: context.colors.primary.withOpacity(0.05),
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: context.colors.textSecondary.withOpacity(0.3),
                            size: 32.r,
                          ),
                        ),
                      )
                          : Container(
                        color: context.colors.primary.withOpacity(0.05),
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: context.colors.textSecondary.withOpacity(0.3),
                          size: 32.r,
                        ),
                      ),
                    ),
                  ),

                  // TOP LEFT - DISCOUNT BADGE
                  if (hasDiscount)
                    Positioned(
                      top: 8.h,
                      left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.red.shade600, Colors.red.shade400],
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.3),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          isNepali
                              ? '-${NumberFormatUtils.formatNumber(discountPercentage, locale)}%'
                              : '-$discountPercentage%',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),

                  // TOP RIGHT - WISHLIST BUTTON
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: BlocBuilder<WishlistBloc, WishlistState>(
                      builder: (context, wishlistState) {
                        final isInWishlist =
                        wishlistState.isProductInWishlist(product.id);

                        return GestureDetector(
                          onTap: () {
                            context.read<WishlistBloc>().add(
                              WishlistToggleEvent(product.id),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(8.r),
                            decoration: BoxDecoration(
                              color: context.colors.surface,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              isInWishlist
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 18.r,
                              color: isInWishlist
                                  ? Colors.red.shade600
                                  : context.colors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // BOTTOM - FREE SHIPPING BADGE (ONLY for featured)
                  if (showFreeShipping && product.isFeatured)
                    Positioned(
                      bottom: 8.h,
                      left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade600,
                          borderRadius: BorderRadius.circular(8.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_shipping_outlined,
                              size: 12.r,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              isNepali ? 'नि:शुल्क डेलिभरी' : 'Free Shipping',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ========================================
            // PRODUCT DETAILS (35% of card)
            // ========================================
            Expanded(
              flex: 35,
              child: Padding(
                padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category Name
                        if (categoryName.isNotEmpty)
                          Text(
                            categoryName.toUpperCase(),
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w600,
                              color: context.colors.primary,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                        if (categoryName.isNotEmpty) SizedBox(height: 3.h),

                        // Product Name
                        Text(
                          productName,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w600,
                            color: context.colors.textPrimary,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),

                    // Bottom section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ========================================
                        // RATING (Only show if reviews exist)
                        // ========================================
                        if (hasReviews) ...[
                          Row(
                            children: [
                              ...List.generate(5, (index) {
                                if (index < rating.floor()) {
                                  return Icon(
                                    Icons.star,
                                    size: 11.r,
                                    color: Colors.amber.shade600,
                                  );
                                } else if (index < rating) {
                                  return Icon(
                                    Icons.star_half,
                                    size: 11.r,
                                    color: Colors.amber.shade600,
                                  );
                                } else {
                                  return Icon(
                                    Icons.star_border,
                                    size: 11.r,
                                    color: Colors.grey.shade400,
                                  );
                                }
                              }),
                              SizedBox(width: 4.w),
                              Text(
                                '${NumberFormatUtils.formatDouble(rating, locale)} (${NumberFormatUtils.formatNumber(product.reviewCount, locale)})',
                                style: TextStyle(
                                  fontSize: 9.sp,
                                  color: context.colors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4.h),
                        ],

                        // ========================================
                        // PRICE SECTION
                        // ========================================
                        Row(
                          children: [
                            Text(
                              NumberFormatUtils.formatCurrency(displayPrice, locale),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: hasDiscount
                                    ? Colors.red.shade600
                                    : context.colors.textPrimary,
                              ),
                            ),
                            if (hasDiscount) ...[
                              SizedBox(width: 5.w),
                              Text(
                                NumberFormatUtils.formatCurrency(product.price, locale),
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: context.colors.textSecondary,
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),

                        // ========================================
                        // STOCK STATUS (Only show if out of stock or low stock)
                        // ========================================
                        if (product.stockQuantity <= 0) ...[
                          SizedBox(height: 4.h),
                          _buildStockBadge(
                            l10n.outOfStock,
                            Colors.red.shade50,
                            Colors.red.shade200,
                            Colors.red.shade700,
                            Icons.cancel_outlined,
                          ),
                        ] else if (product.stockQuantity <= 5) ...[
                          SizedBox(height: 4.h),
                          _buildStockBadge(
                            '${l10n.only} ${NumberFormatUtils.formatNumber(product.stockQuantity, locale)} ${l10n.left}',
                            Colors.orange.shade50,
                            Colors.orange.shade200,
                            Colors.orange.shade700,
                            Icons.warning_amber_outlined,
                          ),
                        ],
                        // NO "IN STOCK" BADGE - Shows nothing if stock > 5
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockBadge(
      String text,
      Color bgColor,
      Color borderColor,
      Color textColor,
      IconData icon,
      ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 6.w,
        vertical: 3.h,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(
          color: borderColor,
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 10.r,
            color: textColor,
          ),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 9.sp,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}