import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../cart/presentation/widgets/cart_badge.dart';
import '../../../main/presentation/screens/main_screen.dart';
import '../bloc/wishlist_bloc.dart';
import '../bloc/wishlist_event.dart';
import '../bloc/wishlist_state.dart';
import '../widgets/wishlist_item_card.dart';
import '../widgets/wishlist_empty_state.dart';
import '../widgets/wishlist_shimmer.dart';

/// Main wishlist screen displaying user's favorite products
/// Features pull-to-refresh, empty states, and floating app bar
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          BlocConsumer<WishlistBloc, WishlistState>(
            listener: (context, state) {
              // Show error snackbar only for authentication-related errors
              if (state.errorMessage.isNotEmpty &&
                  state.errorMessage.toLowerCase().contains('login')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage),
                    backgroundColor: Colors.red.shade600,
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    margin: EdgeInsets.all(16.w),
                  ),
                );
              }
            },
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<WishlistBloc>().add(const WishlistRefreshEvent());
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Top spacing for floating app bar
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.of(context).padding.top + 60.h,
                      ),
                    ),

                    // Main content area - switches between loading, error, empty, and list states
                    if (state.status == WishlistStatus.loading)
                      const SliverFillRemaining(
                        child: WishlistShimmer(),
                      )
                    else if (state.status == WishlistStatus.error)
                      SliverFillRemaining(
                        child: _buildErrorState(context, state.errorMessage, l10n),
                      )
                    else if (state.displayItems.isEmpty)
                        const SliverFillRemaining(
                          child: WishlistEmptyState(),
                        )
                      else
                        _buildWishlistContent(context, state, isNepali),
                  ],
                ),
              );
            },
          ),

          // Floating app bar overlaid on top
          _buildFloatingAppBar(context, l10n, isDarkMode),
        ],
      ),
    );
  }

  /// Builds floating app bar with wishlist info and action buttons
  /// Includes wishlist icon, title, search, cart, and clear buttons
  Widget _buildFloatingAppBar(
      BuildContext context,
      AppLocalizations l10n,
      bool isDarkMode,
      ) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: MediaQuery.of(context).padding.top + 8.h,
          bottom: 12.h,
        ),
        decoration: BoxDecoration(
          color: context.colors.surface.withOpacity(0.95),
          border: Border(
            bottom: BorderSide(
              color: context.colors.textSecondary.withOpacity(0.1),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Wishlist icon indicator
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.08)
                      : Colors.black.withOpacity(0.06),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.favorite_rounded,
                size: 20.r,
                color: context.colors.textPrimary,
              ),
            ),

            SizedBox(width: 12.w),

            // Title section with main heading and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.wishlist,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                      letterSpacing: -0.3,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    l10n.favoriteItems,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: context.colors.textSecondary,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),

            // Search button
            GestureDetector(
              onTap: () => context.push('/search'),
              child: Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.05)
                      : Colors.black.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.06),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    Assets.icons.svg.icSearch.path,
                    width: 20.r,
                    height: 20.r,
                    colorFilter: ColorFilter.mode(
                      context.colors.textPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(width: 8.w),

            // Cart badge with tab switching capability
            const CartBadge(switchTab: true),

            SizedBox(width: 8.w),

            // Clear wishlist button - only shown when wishlist has items
            BlocBuilder<WishlistBloc, WishlistState>(
              builder: (context, state) {
                if (state.displayItems.isEmpty) {
                  return const SizedBox.shrink();
                }

                return GestureDetector(
                  onTap: () => _showClearConfirmation(context, l10n),
                  child: Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.05)
                          : Colors.black.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.08)
                            : Colors.black.withOpacity(0.06),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        Assets.icons.svg.icDelete.path,
                        width: 20.r,
                        height: 20.r,
                        colorFilter: ColorFilter.mode(
                          context.colors.textPrimary,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Builds scrollable list of wishlist items
  /// Each item is interactive and can be removed or tapped for details
  Widget _buildWishlistContent(
      BuildContext context,
      WishlistState state,
      bool isNepali,
      ) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          final item = state.displayItems[index];
          return WishlistItemCard(
            key: Key('wishlist_item_${item.id}'),
            item: item,
            isNepali: isNepali,
            onTap: () {
              context.read<WishlistBloc>().add(
                WishlistItemTappedEvent(
                  productId: item.productId,
                  productName: isNepali ? item.nameNp : item.nameEn,
                ),
              );
              context.push('/product/${item.productId}');
            },
            onRemove: () {
              context.read<WishlistBloc>().add(
                WishlistRemoveEvent(item.id),
              );
            },
          );
        },
        childCount: state.displayItems.length,
      ),
    );
  }

  /// Builds error state UI with retry button
  /// Displayed when wishlist fails to load
  Widget _buildErrorState(
      BuildContext context,
      String error,
      AppLocalizations l10n,
      ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Error icon with circular background
            Container(
              width: 100.r,
              height: 100.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                border: Border.all(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.06),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 50.r,
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: 24.h),

            // Error title
            Text(
              l10n.somethingWentWrong,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),

            // Error message
            Text(
              error,
              style: TextStyle(
                fontSize: 14.sp,
                color: context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),

            // Retry button
            GestureDetector(
              onTap: () {
                context.read<WishlistBloc>().add(const WishlistRefreshEvent());
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 14.h,
                ),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white : Colors.black,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      size: 18.r,
                      color: isDarkMode ? Colors.black : Colors.white,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      l10n.tryAgain,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: isDarkMode ? Colors.black : Colors.white,
                      ),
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

  /// Shows confirmation dialog before clearing entire wishlist
  /// Provides cancel and confirm options
  void _showClearConfirmation(BuildContext context, AppLocalizations l10n) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          l10n.clearWishlist,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: context.colors.textPrimary,
          ),
        ),
        content: Text(
          l10n.clearWishlistConfirmation,
          style: TextStyle(
            fontSize: 14.sp,
            color: context.colors.textSecondary,
          ),
        ),
        actions: [
          // Cancel button
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              l10n.cancel,
              style: TextStyle(
                color: context.colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Confirm clear button
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<WishlistBloc>().add(const WishlistClearEvent());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDarkMode ? Colors.white : Colors.black,
              foregroundColor: isDarkMode ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 10.h,
              ),
            ),
            child: Text(
              l10n.clear,
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}