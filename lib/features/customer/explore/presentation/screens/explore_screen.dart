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
import '../../../products/presentation/widgets/product_card.dart';
import '../widgets/category_chips.dart';
import '../widgets/explore_shimmer_widget.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../bloc/explore_bloc.dart';
import '../bloc/explore_event.dart';
import '../bloc/explore_state.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di.sl<ExploreBloc>()..add(const ExploreLoadedEvent()),
      child: const _ExploreScreenContent(),
    );
  }
}

class _ExploreScreenContent extends StatefulWidget {
  const _ExploreScreenContent();

  @override
  State<_ExploreScreenContent> createState() => _ExploreScreenContentState();
}

class _ExploreScreenContentState extends State<_ExploreScreenContent> {
  final ScrollController _scrollController = ScrollController();
  bool _showAppBar = true;
  double _lastScrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final currentOffset = _scrollController.offset;
    final delta = currentOffset - _lastScrollOffset;

    if (delta > 5 && _showAppBar) {
      setState(() => _showAppBar = false);
    } else if (delta < -5 && !_showAppBar) {
      setState(() => _showAppBar = true);
    }

    _lastScrollOffset = currentOffset;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ExploreBloc>().add(const ExploreLoadMoreEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    return Scaffold(
      backgroundColor: context.colors.background,
      body: BlocBuilder<ExploreBloc, ExploreState>(
        builder: (context, state) {
          return Stack(
            children: [
              // ========================================
              // MAIN CONTENT
              // ========================================
              if (state.status == ExploreStatus.loading && state.displayedProducts.isEmpty)
                const ExploreShimmer()
              else
                RefreshIndicator(
                  onRefresh: () async {
                    context.read<ExploreBloc>().add(const ExploreRefreshedEvent());
                    await Future.delayed(const Duration(milliseconds: 800));
                  },
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: MediaQuery.of(context).padding.top + 60.h,
                        ),
                      ),

                      // Category Chips First
                      if (state.categories.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              SizedBox(height: 12.h),
                              CategoryChips(
                                categories: state.categories,
                                selectedCategoryId: state.selectedCategoryId,
                                onCategorySelected: (categoryId) {
                                  context.read<ExploreBloc>().add(
                                    ExploreCategorySelectedEvent(categoryId),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                      // Filter Bar (Improved Design)
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _FilterBarDelegate(
                          minHeight: 56.h,
                          maxHeight: 56.h,
                          child: _buildFilterBar(context, state, l10n),
                        ),
                      ),

                      // Products Grid
                      _buildProductsGrid(context, state, isNepali, l10n),

                      // Load More Indicator
                      if (state.isLoadingMore)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(16.h),
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  context.colors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),

                      SliverToBoxAdapter(
                        child: SizedBox(height: 100.h),
                      ),
                    ],
                  ),
                ),

              // ========================================
              // AUTO-HIDE APP BAR
              // ========================================
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                top: _showAppBar ? 0 : -(MediaQuery.of(context).padding.top + 60.h),
                left: 0,
                right: 0,
                child: _buildFloatingAppBar(context, l10n),
              ),
            ],
          );
        },
      ),
    );
  }

  // ========================================
  // FLOATING APP BAR (Black & White with SVG)
  // ========================================
  Widget _buildFloatingAppBar(BuildContext context, AppLocalizations l10n) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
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
          // Explore Icon (Black & White)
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
                Assets.icons.svg.icProduct.path,
                width: 20.r,
                height: 20.r,
                colorFilter: ColorFilter.mode(
                  context.colors.textPrimary,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),

          SizedBox(width: 12.w),

          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.explore,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                    letterSpacing: -0.3,
                    height: 1.2,
                  ),
                ),
                Text(
                  l10n.discoverProducts,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: context.colors.textSecondary,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),

          // Search Icon (SVG)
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

          // Cart Badge - Switch to Cart Tab
          const CartBadge(switchTab: true),
        ],
      ),
    );
  }

  // ========================================
  // IMPROVED FILTER BAR
  // ========================================
  Widget _buildFilterBar(
      BuildContext context,
      ExploreState state,
      AppLocalizations l10n,
      ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
      decoration: BoxDecoration(
        color: context.colors.background,

      ),
      child: Row(
        children: [
          // Sort Option Dropdown Style
          Expanded(
            child: GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (_) => FilterBottomSheet(
                    currentSort: state.sortOption,
                    onSortSelected: (option) {
                      context.read<ExploreBloc>().add(
                        ExploreSortChangedEvent(option),
                      );
                    },
                  ),
                );
              },
              child: Container(
                height: 36.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.05)
                      : Colors.black.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.06),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      Assets.icons.svg.icSort.path,
                      width: 16.r,
                      height: 16.r,
                      colorFilter: ColorFilter.mode(
                        context.colors.textSecondary,
                        BlendMode.srcIn,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        _getSortLabel(state.sortOption, l10n),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: context.colors.textPrimary,
                          height: 1.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down_rounded,
                      size: 20.r,
                      color: context.colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),

          SizedBox(width: 12.w),

          // Filter Button (Improved Design)
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (_) => FilterBottomSheet(
                  currentSort: state.sortOption,
                  onSortSelected: (option) {
                    context.read<ExploreBloc>().add(
                      ExploreSortChangedEvent(option),
                    );
                  },
                ),
              );
            },
            child: Container(
              height: 36.h,
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [Colors.white, Colors.grey.shade200]
                      : [Colors.black, Colors.grey.shade900],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(8.r),
                boxShadow: [
                  BoxShadow(
                    color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    Assets.icons.svg.icFilter.path,
                    width: 16.r,
                    height: 16.r,
                    colorFilter: ColorFilter.mode(
                      isDarkMode ? Colors.black : Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    l10n.filter,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode ? Colors.black : Colors.white,
                      letterSpacing: 0.2,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSortLabel(SortOption option, AppLocalizations l10n) {
    switch (option) {
      case SortOption.nameAsc:
        return l10n.nameAZ;
      case SortOption.nameDesc:
        return l10n.nameZA;
      case SortOption.priceAsc:
        return l10n.priceLowToHigh;
      case SortOption.priceDesc:
        return l10n.priceHighToLow;
      case SortOption.newest:
        return l10n.newest;
      case SortOption.rating:
        return l10n.topRated;
    }
  }

  Widget _buildProductsGrid(
      BuildContext context,
      ExploreState state,
      bool isNepali,
      AppLocalizations l10n,
      ) {
    if (state.status == ExploreStatus.error) {
      return SliverFillRemaining(
        child: _buildError(context, state.errorMessage, l10n),
      );
    }

    if (state.displayedProducts.isEmpty) {
      return SliverFillRemaining(
        child: _buildEmpty(l10n),
      );
    }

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
            final product = state.displayedProducts[index];
            final productName = isNepali ? product.nameNp : product.nameEn;

            return ProductCard(
              product: product,
              onTap: () {
                context.read<ExploreBloc>().add(
                  ExploreProductTappedEvent(
                    productId: product.id,
                    productName: productName,
                  ),
                );
                context.push('/product/${product.id}',
                    extra: {'product': product});
              },
            );
          },
          childCount: state.displayedProducts.length,
        ),
      ),
    );
  }

  Widget _buildEmpty(AppLocalizations l10n) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80.r,
            height: 80.r,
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
              size: 40.r,
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            l10n.noProductsFound,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: context.colors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Try adjusting your filters',
            style: TextStyle(
              fontSize: 13.sp,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(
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
                context.read<ExploreBloc>().add(const ExploreRefreshedEvent());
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

// ========================================
// PERSISTENT HEADER DELEGATE
// ========================================
class _FilterBarDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _FilterBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_FilterBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}