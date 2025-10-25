import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/banner_entity.dart';

/// A card widget that displays a banner with its image, title, subtitle,
/// and status indicators.
///
/// Includes edit and delete action buttons, status badges, and displays
/// both English and Nepali content.
class BannerCard extends StatefulWidget {
  /// The banner entity to display
  final BannerEntity banner;

  /// Callback when edit button is pressed
  final VoidCallback onEdit;

  /// Callback when delete button is pressed
  final VoidCallback onDelete;

  const BannerCard({
    Key? key,
    required this.banner,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<BannerCard> createState() => _BannerCardState();
}

class _BannerCardState extends State<BannerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _elevationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller for hover effect
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    // Configure elevation animation for smooth hover transition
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

    return MouseRegion(
      // Handle hover state changes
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
                    ? colors.primary.withOpacity(0.3)
                    : (isDarkMode
                          ? colors.primary.withOpacity(0.15)
                          : Colors.grey.withOpacity(0.1)),
                width: _isHovered ? 2 : 1,
              ),
              boxShadow: [
                if (!isDarkMode)
                  BoxShadow(
                    color: Colors.black.withOpacity(_isHovered ? 0.15 : 0.08),
                    blurRadius: _elevationAnimation.value * 3 + 15,
                    spreadRadius: _elevationAnimation.value * 0.6,
                    offset: Offset(0, _elevationAnimation.value * 0.5 + 5),
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Banner Image Section
                Stack(
                  children: [
                    // Display banner image with rounded top corners
                    ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20.r),
                        topRight: Radius.circular(20.r),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 300.h,
                        child: _buildBannerImage(context),
                      ),
                    ),

                    // Gradient overlay for better text readability
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20.r),
                            topRight: Radius.circular(20.r),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.transparent,
                              Colors.black.withOpacity(0.1),
                              Colors.black.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Status Badges (Active/Inactive and Display Order)
                    Positioned(
                      top: 12.h,
                      left: 12.w,
                      child: Row(
                        children: [
                          _buildStatusBadge(
                            widget.banner.isActive
                                ? l10n.active
                                : l10n.inactive,
                            widget.banner.isActive
                                ? colors.success
                                : colors.error,
                          ),
                          SizedBox(width: 8.w),
                          _buildStatusBadge(
                            "${l10n.displayOrder}: ${widget.banner.displayOrder}",
                            Colors.blue,
                          ),
                        ],
                      ),
                    ),

                    // Action Buttons (Edit and Delete)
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

                    // Banner Title and Subtitle Overlay
                    Positioned(
                      bottom: 16.h,
                      left: 16.w,
                      right: 16.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.banner.titleEn,
                            style: AppTextStyles.h6.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  offset: const Offset(1, 1),
                                  blurRadius: 4,
                                  color: Colors.black.withOpacity(0.8),
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.banner.subtitleEn.isNotEmpty)
                            SizedBox(height: 6.h),
                          if (widget.banner.subtitleEn.isNotEmpty)
                            Text(
                              widget.banner.subtitleEn,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: Colors.white.withOpacity(0.9),
                                shadows: [
                                  Shadow(
                                    offset: const Offset(1, 1),
                                    blurRadius: 4,
                                    color: Colors.black.withOpacity(0.8),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Details Section (Nepali Title and Action Link)
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Nepali Title Label
                                Text(
                                  'नेपाली शीर्षक',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                // Display Nepali Title or Fallback
                                Text(
                                  widget.banner.titleNp.isNotEmpty
                                      ? widget.banner.titleNp
                                      : l10n.noNepaliName,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Action Link Indicator
                          if (widget.banner.actionLink.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: colors.primary.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.link_rounded,
                                    size: 14.sp,
                                    color: colors.primary,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    l10n.link,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Loads and displays the banner image, with fallback for errors.
  Widget _buildBannerImage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return widget.banner.imageUrl.isNotEmpty
        ? Image.network(
            widget.banner.imageUrl,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _buildPlaceholder(context),
          )
        : _buildPlaceholder(context);
  }

  /// Builds a placeholder widget for missing or failed banner images.
  Widget _buildPlaceholder(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withOpacity(0.2),
            colors.primary.withOpacity(0.1),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_outlined,
              size: 48.sp,
              color: colors.primary.withOpacity(0.6),
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.noImage,
              style: AppTextStyles.labelMedium.copyWith(
                color: colors.primary.withOpacity(0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a status badge with the specified text and color.
  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: AppTextStyles.labelSmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// Builds an action button (edit or delete) with the specified icon and color.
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
            ? Colors.black.withOpacity(0.6)
            : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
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
