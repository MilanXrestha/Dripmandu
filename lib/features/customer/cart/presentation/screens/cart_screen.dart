import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../main/presentation/screens/main_screen.dart';
import '../../../wishlist/presentation/widgets/wishlist_badge.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_empty_state.dart';
import '../widgets/cart_shimmer.dart';
import '../widgets/cart_summary.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          BlocConsumer<CartBloc, CartState>(
            listener: (context, state) {
              // Only show critical errors
              if (state.errorMessage.isNotEmpty &&
                  !state.errorMessage.contains('Please login')) {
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
                  context.read<CartBloc>().add(const CartRefreshEvent());
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Spacer for app bar
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.of(context).padding.top + 60.h,
                      ),
                    ),

                    // Content
                    if (state.status == CartStatus.loading)
                      const SliverFillRemaining(
                        child: CartShimmer(),
                      )
                    else if (state.status == CartStatus.error)
                      SliverFillRemaining(
                        child: _buildErrorState(context, state.errorMessage, l10n),
                      )
                    else if (state.displayItems.isEmpty)
                        const SliverFillRemaining(
                          child: CartEmptyState(),
                        )
                      else
                        _buildCartContent(context, state, isNepali),

                    // Bottom padding for summary
                    if (state.displayItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: SizedBox(height: 260.h),
                      ),
                  ],
                ),
              );
            },
          ),

          // Floating App Bar
          _buildFloatingAppBar(context, l10n, isDarkMode),

          // Floating Cart Summary
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              if (state.displayItems.isEmpty) {
                return const SizedBox.shrink();
              }

              return Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: CartSummary(
                  cart: state.cart,
                  isNepali: isNepali,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ========================================
  // FLOATING APP BAR
  // ========================================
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
            // Cart Icon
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
              child: Center(
                child: SvgPicture.asset(
                  Assets.icons.svg.icShoppingBag.path,
                  width: 18.r,
                  height: 18.r,
                  colorFilter: ColorFilter.mode(
                    context.colors.textPrimary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),

            SizedBox(width: 12.w),

            // Title with Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cart,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                      letterSpacing: -0.3,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    l10n.reviewYourItems,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: context.colors.textSecondary,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),

            // Search Icon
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

            // Wishlist Badge - Switch to Wishlist Tab
            const WishlistBadge(switchTab: true),

            SizedBox(width: 8.w),

            // Delete/Clear Button
            BlocBuilder<CartBloc, CartState>(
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

  // ========================================
  // CART CONTENT
  // ========================================
  Widget _buildCartContent(
      BuildContext context,
      CartState state,
      bool isNepali,
      ) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          final item = state.displayItems[index];
          return CartItemCard(
            key: Key('cart_item_${item.id}'),
            item: item,
            isNepali: isNepali,
            onTap: () {
              context.read<CartBloc>().add(
                CartItemTappedEvent(
                  productId: item.productId,
                  productName: isNepali ? item.nameNp : item.nameEn,
                ),
              );
              context.push('/product/${item.productId}');
            },
            onQuantityChanged: (quantity) {
              context.read<CartBloc>().add(
                CartUpdateQuantityEvent(
                  itemId: item.id,
                  quantity: quantity,
                ),
              );
            },
            onRemove: () {
              context.read<CartBloc>().add(
                CartRemoveItemEvent(item.id),
              );
            },
          );
        },
        childCount: state.displayItems.length,
      ),
    );
  }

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
            Text(
              l10n.somethingWentWrong,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              error,
              style: TextStyle(
                fontSize: 14.sp,
                color: context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            GestureDetector(
              onTap: () {
                context.read<CartBloc>().add(const CartRefreshEvent());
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
          l10n.clearCart,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: context.colors.textPrimary,
          ),
        ),
        content: Text(
          l10n.clearCartConfirmation,
          style: TextStyle(
            fontSize: 14.sp,
            color: context.colors.textSecondary,
          ),
        ),
        actions: [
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
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<CartBloc>().add(const CartClearEvent());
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
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}