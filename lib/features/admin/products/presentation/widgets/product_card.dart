import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../domain/entities/product_entity.dart';
import '../../../../../generated/app_localizations.dart';

/// A card widget that displays product information with images, pricing,
/// and action buttons for editing and deleting.
///
/// Features hover animations and visual indicators for product status,
/// discounts, stock levels, and variants.
class ProductCard extends StatefulWidget {
  final ProductEntity product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _elevationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _elevationAnimation = Tween<double>(begin: 0, end: 4).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    // Determine if we have valid data to display
    final hasEnglishName = widget.product.nameEn.trim().isNotEmpty;
    final hasNepaliName = widget.product.nameNp.trim().isNotEmpty;
    final hasImages = widget.product.images.isNotEmpty;
    final hasDiscount = widget.product.discountPrice != null &&
        widget.product.discountPrice! < widget.product.price;
    final hasVariants = widget.product.variants.isNotEmpty;

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _hoverController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _hoverController.reverse();
      },
      child: AnimatedBuilder(
        animation: _hoverController,
        builder: (context, child) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: isDarkMode ? colors.surface : colors.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: _isHovered
                    ? colors.primary.withAlpha(76) // Alpha 0.3
                    : (isDarkMode
                    ? colors.primary.withAlpha(38) // Alpha 0.15
                    : Colors.grey.withAlpha(25)), // Alpha 0.1
                width: _isHovered ? 2 : 1,
              ),
              boxShadow: [
                if (!isDarkMode)
                  BoxShadow(
                    color: Colors.black.withAlpha(
                        _isHovered ? 31 : 20), // Alpha 0.12 or 0.08
                    blurRadius: _elevationAnimation.value * 2 + 15,
                    spreadRadius: _elevationAnimation.value * 0.5,
                    offset: Offset(0, _elevationAnimation.value * 0.5 + 5),
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image Section
                Expanded(
                  flex: 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20.r),
                          topRight: Radius.circular(20.r),
                        ),
                        child: hasImages
                            ? _buildProductImage()
                            : _buildPlaceholder(context),
                      ),

                      // Badges
                      Positioned(
                        top: 12.h,
                        left: 12.w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.product.isNewArrival)
                              _buildBadge(l10n.newLabel, Colors.blue),
                            if (widget.product.isFeatured)
                              _buildBadge(l10n.featuredLabel, colors.primary),
                            if (widget.product.isBestDeal)
                              _buildBadge(l10n.dealLabel, Colors.orange),
                            if (widget.product.isTopRated)
                              _buildBadge(l10n.topRatedLabel, Colors.green),
                          ],
                        ),
                      ),

                      // Action buttons
                      Positioned(
                        top: 12.h,
                        right: 12.w,
                        child: Row(
                          children: [
                            _buildActionButton(
                              context,
                              Icons.edit_rounded,
                              colors.primary,
                              widget.onEdit,
                            ),
                            SizedBox(width: 8.w),
                            _buildActionButton(
                              context,
                              Icons.delete_rounded,
                              colors.error,
                              widget.onDelete,
                            ),
                          ],
                        ),
                      ),

                      // Discount badge
                      if (hasDiscount)
                        Positioned(
                          bottom: 12.h,
                          left: 12.w,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: colors.error,
                              borderRadius: BorderRadius.circular(20.r),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.error.withAlpha(76), // Alpha 0.3
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              '-${((1 - (widget.product.discountPrice! / widget.product.price)) * 100).round()}%',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                      // Variants badge
                      if (hasVariants)
                        Positioned(
                          bottom: 12.h,
                          right: 12.w,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.purple,
                              borderRadius: BorderRadius.circular(20.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.purple.withAlpha(76), // Alpha 0.3
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              widget.product.variants.length == 1
                                  ? l10n.variantCountSingular
                                  : l10n.variantCount(
                                  NumberFormatUtils.formatNumber(
                                      widget.product.variants.length,
                                      locale)),
                              style: AppTextStyles.labelSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                      // Stock badge
                      Positioned(
                        bottom: hasVariants ? 48.h : 12.h,
                        right: 12.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: widget.product.stockQuantity > 0
                                ? colors.success
                                : colors.error,
                            borderRadius: BorderRadius.circular(20.r),
                            boxShadow: [
                              BoxShadow(
                                color: (widget.product.stockQuantity > 0
                                    ? colors.success
                                    : colors.error)
                                    .withAlpha(76), // Alpha 0.3
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            widget.product.stockQuantity > 0
                                ? l10n.inStock(
                                NumberFormatUtils.formatNumber(
                                    widget.product.stockQuantity, locale))
                                : l10n.outOfStock,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content Section
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category
                        Text(
                          widget.product.categoryNameEn?.isNotEmpty == true
                              ? widget.product.categoryNameEn!
                              : l10n.uncategorized,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),

                        // English Name
                        Text(
                          hasEnglishName
                              ? widget.product.nameEn
                              : l10n.noEnglishName,
                          style: AppTextStyles.h6.copyWith(
                            color: hasEnglishName
                                ? colors.textPrimary
                                : colors.textSecondary.withAlpha(153), // Alpha 0.6
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),

                        // Nepali Name
                        if (hasNepaliName)
                          Text(
                            widget.product.nameNp,
                            style: AppTextStyles.labelLarge.copyWith(
                              color: colors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        else
                          Text(
                            l10n.noNepaliName,
                            style: AppTextStyles.labelMedium.copyWith(
                              color: colors.textSecondary.withAlpha(153), // Alpha 0.6
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                        SizedBox(height: 12.h),

                        // Price section
                        Row(
                          children: [
                            if (hasDiscount) ...[
                              Text(
                                l10n.currencyFormat(
                                    widget.product.discountPrice!
                                        .toStringAsFixed(0)),
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.primary,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                l10n.currencyFormat(
                                    widget.product.price.toStringAsFixed(0)),
                                style: AppTextStyles.bodySmall.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ] else
                              Text(
                                l10n.currencyFormat(
                                    widget.product.price.toStringAsFixed(0)),
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.primary,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the product image from the product's image list
  Widget _buildProductImage() {
    // Find primary image or use first image
    final primaryImage = widget.product.images.firstWhere(
          (img) => img.isPrimary,
      orElse: () => widget.product.images.first,
    );

    String imageUrl = primaryImage.imageUrl;

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildImageLoadingPlaceholder(context);
      },
      errorBuilder: (context, error, stackTrace) {
        
        
        return _buildPlaceholder(context);
      },
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
      },
    );
  }

  /// Builds a loading placeholder while the image is loading
  Widget _buildImageLoadingPlaceholder(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withAlpha(51), // Alpha 0.2
            colors.primary.withAlpha(13), // Alpha 0.05
          ],
        ),
      ),
      child: Center(
        child: CircularProgressIndicator(
          color: colors.primary,
          strokeWidth: 2.w,
        ),
      ),
    );
  }

  /// Builds a placeholder when no image is available
  Widget _buildPlaceholder(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withAlpha(76), // Alpha 0.3
            colors.primary.withAlpha(25), // Alpha 0.1
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48.sp,
              color: colors.primary.withAlpha(179), // Alpha 0.7
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.noImage,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.primary.withAlpha(179), // Alpha 0.7
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a badge with the specified text and color
  Widget _buildBadge(String text, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 4.h,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(76), // Alpha 0.3
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: AppTextStyles.labelSmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Builds an action button for edit or delete operations
  Widget _buildActionButton(
      BuildContext context,
      IconData icon,
      Color color,
      VoidCallback onPressed,
      ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.black.withAlpha(153) // Alpha 0.6
            : Colors.white.withAlpha(230), // Alpha 0.9
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(51), // Alpha 0.2
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.all(8.w),
            child: Icon(
              icon,
              color: color,
              size: 18.sp,
            ),
          ),
        ),
      ),
    );
  }
}