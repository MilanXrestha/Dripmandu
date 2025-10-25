import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../cart/presentation/widgets/cart_badge.dart';
import '../../../wishlist/presentation/widgets/wishlist_badge.dart';
import '../bloc/products/products_list_bloc.dart';
import '../bloc/products/products_list_event.dart';
import '../bloc/products/products_list_state.dart';
import '../widgets/product_card.dart';
import '../widgets/products_list_shimmer.dart';

class ProductsListScreen extends StatelessWidget {
  final String type;
  final String? title;

  const ProductsListScreen({
    super.key,
    required this.type,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    return BlocProvider(
      create: (_) => di.sl<ProductsListBloc>()..add(ProductsListLoadEvent(type)),
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: Stack(
          children: [
            BlocBuilder<ProductsListBloc, ProductsListState>(
              builder: (context, state) {
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<ProductsListBloc>().add(
                      ProductsListRefreshEvent(type),
                    );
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

                      // Gap between app bar and grid
                      SliverToBoxAdapter(
                        child: SizedBox(height: 16.h),
                      ),

                      // Content
                      if (state.status == ProductsListStatus.loading)
                        const SliverFillRemaining(
                          child: ProductsListShimmer(),
                        )
                      else if (state.status == ProductsListStatus.error)
                        SliverFillRemaining(
                          child: _buildErrorState(context, state.errorMessage, l10n),
                        )
                      else if (state.products.isEmpty)
                          SliverFillRemaining(
                            child: _buildEmptyState(context, l10n),
                          )
                        else
                          _buildProductsGrid(context, state, isNepali),

                      // Bottom padding
                      SliverToBoxAdapter(
                        child: SizedBox(height: 24.h),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Floating App Bar
            _buildFloatingAppBar(context, l10n, isDarkMode),
          ],
        ),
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
            // Back Button
            GestureDetector(
              onTap: () => context.pop(),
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
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20.r,
                  color: context.colors.textPrimary,
                ),
              ),
            ),

            SizedBox(width: 12.w),

            // Title with Product Count
            Expanded(
              child: BlocBuilder<ProductsListBloc, ProductsListState>(
                builder: (context, state) {
                  final displayTitle = title ?? _getTitle(type, l10n);
                  final productCount = state.products.length;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayTitle,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: context.colors.textPrimary,
                          letterSpacing: -0.3,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (state.status == ProductsListStatus.loaded)
                        Text(
                          '$productCount ${productCount == 1 ? 'product' : 'products'}',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: context.colors.textSecondary,
                            height: 1.2,
                          ),
                        ),
                    ],
                  );
                },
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

            // Wishlist Badge - Pop and switch to Wishlist Tab
            const WishlistBadge(switchTab: true),

            SizedBox(width: 8.w),

            // Cart Badge - Pop and switch to Cart Tab
            const CartBadge(switchTab: true),
          ],
        ),
      ),
    );
  }

  String _getTitle(String type, AppLocalizations l10n) {
    switch (type.toLowerCase()) {
      case 'featured':
        return l10n.featuredProducts;
      case 'new_arrival':
        return l10n.newArrivals;
      case 'top_rated':
        return l10n.topRatedProducts;
      case 'best_deal':
        return l10n.bestDeals;
      default:
        return l10n.products;
    }
  }

  // ========================================
  // PRODUCTS GRID
  // ========================================
  Widget _buildProductsGrid(
      BuildContext context,
      ProductsListState state,
      bool isNepali,
      ) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.56,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
        ),
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final product = state.products[index];
            return ProductCard(
              product: product,
              onTap: () {
                context.read<ProductsListBloc>().add(
                  ProductTappedEvent(
                    productId: product.id,
                    productName: isNepali ? product.nameNp : product.nameEn,
                  ),
                );
              },
            );
          },
          childCount: state.products.length,
        ),
      ),
    );
  }

  // ========================================
  // EMPTY STATE
  // ========================================
  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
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
                Icons.inventory_2_outlined,
                size: 50.r,
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.noProductsAvailable,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'No products available yet',
              style: TextStyle(
                fontSize: 14.sp,
                color: context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ========================================
  // ERROR STATE
  // ========================================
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
                context.read<ProductsListBloc>().add(
                  ProductsListRefreshEvent(type),
                );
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
}