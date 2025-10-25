import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../cart/presentation/widgets/cart_badge.dart';
import '../../../products/presentation/widgets/product_card.dart';
import '../../../wishlist/presentation/widgets/wishlist_badge.dart';
import '../bloc/category_detail/category_detail_bloc.dart';
import '../bloc/category_detail/category_detail_event.dart';
import '../bloc/category_detail/category_detail_state.dart';
import '../../../../admin/categories/domain/entities/category_entity.dart';
import '../widgets/category_detail_shimmer.dart';

class CategoryDetailScreen extends StatelessWidget {
  final String categoryId;
  final String? categoryName;
  final CategoryEntity? category;

  const CategoryDetailScreen({
    super.key,
    required this.categoryId,
    this.categoryName,
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    return BlocProvider(
      create: (_) => di.sl<CategoryDetailBloc>()
        ..add(CategoryDetailLoadEvent(categoryId)),
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: Stack(
          children: [
            BlocBuilder<CategoryDetailBloc, CategoryDetailState>(
              builder: (context, state) {
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<CategoryDetailBloc>().add(
                      CategoryDetailRefreshEvent(categoryId),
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

                      // Category Description Card (if available)
                      if (state.status == CategoryDetailStatus.loaded &&
                          state.category != null)
                        SliverToBoxAdapter(
                          child: _buildCategoryHeader(
                            context,
                            state.category!,
                            isNepali,
                          ),
                        ),

                      // Gap between header and grid
                      SliverToBoxAdapter(
                        child: SizedBox(height: 16.h),
                      ),

                      // Content
                      if (state.status == CategoryDetailStatus.loading)
                        const SliverFillRemaining(
                          child: CategoryDetailShimmer(),
                        )
                      else if (state.status == CategoryDetailStatus.error)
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

            // Category Name
            Expanded(
              child: BlocBuilder<CategoryDetailBloc, CategoryDetailState>(
                builder: (context, state) {
                  final displayName = categoryName ?? l10n.category;
                  final productCount = state.products.length;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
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
                      if (state.status == CategoryDetailStatus.loaded)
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

  // ========================================
  // CATEGORY HEADER (With Description)
  // ========================================
  Widget _buildCategoryHeader(
      BuildContext context,
      CategoryEntity category,
      bool isNepali,
      ) {
    final categoryDescription = isNepali
        ? category.descriptionNp
        : category.descriptionEn;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Don't show header if there's no image and no description
    if (category.imageUrl.isEmpty && categoryDescription.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Image (if available)
          if (category.imageUrl.isNotEmpty)
            Container(
              width: 70.r,
              height: 70.r,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: isDarkMode
                    ? Colors.white.withOpacity(0.03)
                    : Colors.black.withOpacity(0.02),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: CachedNetworkImage(
                  imageUrl: category.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.03)
                        : Colors.black.withOpacity(0.02),
                    child: Center(
                      child: SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            context.colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.03)
                        : Colors.black.withOpacity(0.02),
                    child: Icon(
                      Icons.category_rounded,
                      color: context.colors.textSecondary,
                      size: 32.r,
                    ),
                  ),
                ),
              ),
            ),

          if (category.imageUrl.isNotEmpty) SizedBox(width: 14.w),

          // Category Description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (categoryDescription.isNotEmpty)
                  Text(
                    categoryDescription,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: context.colors.textSecondary,
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // PRODUCTS GRID
  // ========================================
  Widget _buildProductsGrid(
      BuildContext context,
      CategoryDetailState state,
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
                context.read<CategoryDetailBloc>().add(
                  CategoryProductTappedEvent(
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
              l10n.noProductsFound,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'No products in this category yet',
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
                context.read<CategoryDetailBloc>().add(
                  CategoryDetailRefreshEvent(categoryId),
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