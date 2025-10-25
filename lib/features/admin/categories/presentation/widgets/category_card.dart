import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/category_entity.dart';

/// A widget that displays a category card with image, name, description,
/// and action buttons for editing and deleting.
class CategoryCard extends StatefulWidget {
  /// The category entity to display.
  final CategoryEntity category;

  /// Callback for the edit button action.
  final VoidCallback onEdit;

  /// Callback for the delete button action.
  final VoidCallback onDelete;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard>
    with SingleTickerProviderStateMixin {
  /// Animation controller for hover effects.
  late AnimationController _hoverController;

  /// Animation for elevating the card on hover.
  late Animation<double> _elevationAnimation;

  /// Tracks whether the card is currently hovered.
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller for hover effects
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    // Create elevation animation for card
    _elevationAnimation = Tween<double>(begin: 0, end: 4).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    // Clean up animation controller to prevent memory leaks
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    // Determine if valid data is available for display
    final hasEnglishName = widget.category.nameEn.trim().isNotEmpty;
    final hasNepaliName = widget.category.nameNp.trim().isNotEmpty;
    final hasImage = widget.category.imageUrl.trim().isNotEmpty;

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
                      _isHovered ? 31 : 20,
                    ), // Alpha 0.12 or 0.08
                    blurRadius: _elevationAnimation.value * 2 + 15,
                    spreadRadius: _elevationAnimation.value * 0.5,
                    offset: Offset(0, _elevationAnimation.value * 0.5 + 5),
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image section with action buttons and product count badge
                Expanded(
                  flex: 6,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20.r),
                          topRight: Radius.circular(20.r),
                        ),
                        child: hasImage
                            ? Image.network(
                                widget.category.imageUrl,
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return _buildImageLoadingPlaceholder(
                                        context,
                                      );
                                    },
                                errorBuilder: (context, error, stackTrace) {
                                  return _buildPlaceholder(context);
                                },
                              )
                            : _buildPlaceholder(context),
                      ),

                      // Action buttons (edit, delete)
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

                      // Product count badge
                      Positioned(
                        bottom: 12.h,
                        left: 12.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(20.r),
                            boxShadow: [
                              BoxShadow(
                                color: colors.primary.withAlpha(76),
                                // Alpha 0.3
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            widget.category.productCount == 1
                                ? l10n.productCountSingular
                                : l10n.productCount(
                                    NumberFormatUtils.formatNumber(
                                      widget.category.productCount,
                                      locale,
                                    ),
                                  ),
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

                // Content section - category name, description, etc.
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // English name
                        Text(
                          hasEnglishName
                              ? widget.category.nameEn
                              : 'No English Name',
                          style: AppTextStyles.h6.copyWith(
                            color: colors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),

                        // Nepali name
                        Text(
                          hasNepaliName
                              ? widget.category.nameNp
                              : 'No Nepali Name',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        // Description - show if available, otherwise show placeholder
                        if (widget.category.descriptionEn.isNotEmpty) ...[
                          SizedBox(height: 8.h),
                          Expanded(
                            child: Text(
                              widget.category.descriptionEn,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary.withAlpha(204),
                                // Alpha 0.8
                                height: 1.3,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ] else ...[
                          SizedBox(height: 8.h),
                          Expanded(
                            child: Text(
                              'No description available',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary.withAlpha(153),
                                // Alpha 0.6
                                fontStyle: FontStyle.italic,
                                height: 1.3,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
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

  /// Builds a loading placeholder for the image while it's being loaded.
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
        child: CircularProgressIndicator(color: colors.primary, strokeWidth: 2),
      ),
    );
  }

  /// Builds a placeholder when the image is not available.
  Widget _buildPlaceholder(BuildContext context) {
    final colors = context.colors;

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
              Icons.category_rounded,
              size: 48.sp,
              color: colors.primary.withAlpha(179), // Alpha 0.7
            ),
            SizedBox(height: 8.h),
            Text(
              'No Image',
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

  /// Builds an action button (edit or delete).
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
            child: Icon(icon, color: color, size: 18.sp),
          ),
        ),
      ),
    );
  }
}
