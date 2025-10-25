import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_cart/features/customer/products/presentation/widgets/product_image_section.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../../main/presentation/cubit/bottom_nav_cubit.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart'; // ADD
import '../../../wishlist/presentation/bloc/wishlist_bloc.dart';
import '../../../wishlist/presentation/bloc/wishlist_event.dart';
import '../../../wishlist/presentation/bloc/wishlist_state.dart';
import '../bloc/product_detail/product_detail_bloc.dart';
import '../bloc/product_detail/product_detail_event.dart';
import '../bloc/product_detail/product_detail_state.dart';
import '../widgets/product_info_section.dart';
import '../widgets/product_variant_selector.dart';
import '../widgets/product_actions.dart';
import '../widgets/related_products.dart';
import '../widgets/reviews_section.dart';

class ProductDetailScreen extends StatelessWidget {
  final String productId;
  final ProductEntity? product;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.product,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
        isDarkMode ? Brightness.light : Brightness.dark,
      ),
    );

    // Get CustomerDataBloc from context
    final customerDataBloc = context.read<CustomerDataBloc>();

    return BlocProvider(
      create: (_) => di.sl<ProductDetailBloc>(
        param1: customerDataBloc, // Pass CustomerDataBloc
      )..add(ProductDetailLoadEvent(productId)),
      child: BlocConsumer<ProductDetailBloc, ProductDetailState>(
        listener: (context, state) {
          if (state.errorMessage.isNotEmpty &&
              !state.errorMessage.contains('success') &&
              !state.errorMessage.contains('added')) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: colors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                margin: EdgeInsets.all(16.w),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == ProductDetailStatus.loading) {
            return Scaffold(
              backgroundColor: colors.background,
              body: _buildLoadingState(context, colors),
            );
          }

          if (state.status == ProductDetailStatus.error) {
            return Scaffold(
              backgroundColor: colors.background,
              body: _buildErrorState(
                context,
                state.errorMessage,
                l10n,
                colors,
              ),
            );
          }

          if (state.product == null) {
            return Scaffold(
              backgroundColor: colors.background,
              body: _buildErrorState(
                context,
                'Product not found',
                l10n,
                colors,
              ),
            );
          }

          return _buildLoadedState(context, state, l10n, colors, isDarkMode);
        },
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context, colors) {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
      ),
    );
  }

  Widget _buildErrorState(
      BuildContext context,
      String error,
      AppLocalizations l10n,
      colors,
      ) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80.r, color: colors.error),
              SizedBox(height: 24.h),
              Text(
                l10n.somethingWentWrong,
                style: AppTextStyles.h4.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              Text(
                error,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 32.h),
              ElevatedButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back),
                label: Text(l10n.goBack),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: 32.w,
                    vertical: 16.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadedState(
      BuildContext context,
      ProductDetailState state,
      AppLocalizations l10n,
      colors,
      bool isDarkMode,
      ) {
    final product = state.product!;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          // Main Content
          CustomScrollView(
            slivers: [
              // App Bar with Cart-style Icons
              SliverAppBar(
                floating: true,
                snap: true,
                backgroundColor: colors.surface.withOpacity(0.95),
                elevation: 0,
                systemOverlayStyle: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness:
                  isDarkMode ? Brightness.light : Brightness.dark,
                ),
                toolbarHeight: 56.h,
                leadingWidth: 56.w,
                leading: Padding(
                  padding: EdgeInsets.only(left: 16.w),
                  child: Center(
                    child: GestureDetector(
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
                          Icons.arrow_back,
                          size: 20.r,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                actions: [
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
                            colors.textPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),

                  // Wishlist Icon
                  BlocBuilder<WishlistBloc, WishlistState>(
                    builder: (context, wishlistState) {
                      final isInWishlist = wishlistState.isProductInWishlist(
                        product.id,
                      );

                      return GestureDetector(
                        onTap: () {
                          context.read<WishlistBloc>().add(
                            WishlistToggleEvent(product.id),
                          );
                        },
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
                            child: Icon(
                              isInWishlist
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 20.r,
                              color: isInWishlist
                                  ? Colors.red.shade600
                                  : colors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(width: 8.w),

                  // Cart Icon
                  Builder(
                    builder: (context) {
                      return GestureDetector(
                        onTap: () {
                          context.pop();
                          Future.microtask(() {
                            di.sl<BottomNavCubit>().getNavBarItem(
                              NavBarItem.cart,
                            );
                          });
                        },
                        child: BlocBuilder<CartBloc, CartState>(
                          builder: (context, cartState) {
                            final itemCount = cartState.cart.items.fold<int>(
                              0,
                                  (total, item) => total + item.quantity,
                            );

                            return Container(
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
                              child: Stack(
                                children: [
                                  Center(
                                    child: SvgPicture.asset(
                                      Assets.icons.svg.icBagOutline.path,
                                      width: 20.r,
                                      height: 20.r,
                                      colorFilter: ColorFilter.mode(
                                        colors.textPrimary,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                  if (itemCount > 0)
                                    Positioned(
                                      right: 1.r,
                                      top: 1.r,
                                      child: Container(
                                        padding: EdgeInsets.all(3.r),
                                        decoration: BoxDecoration(
                                          color: isDarkMode
                                              ? Colors.white
                                              : Colors.black,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isDarkMode
                                                ? const Color(0xFF1A1D22)
                                                : colors.surface,
                                            width: 1.5,
                                          ),
                                        ),
                                        constraints: BoxConstraints(
                                          minWidth: 16.r,
                                          minHeight: 16.r,
                                        ),
                                        child: Center(
                                          child: Text(
                                            itemCount > 9
                                                ? '9+'
                                                : itemCount.toString(),
                                            style: TextStyle(
                                              color: isDarkMode
                                                  ? Colors.black
                                                  : Colors.white,
                                              fontSize: itemCount > 9
                                                  ? 8.sp
                                                  : 9.sp,
                                              fontWeight: FontWeight.bold,
                                              height: 1,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

                  SizedBox(width: 16.w),
                ],
              ),

              // Product Images
              SliverToBoxAdapter(
                child: ProductImageSection(product: product),
              ),

              // Product Content
              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24.r),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Info (with quantity selector)
                      ProductInfoSection(
                        product: product,
                        currentPrice: state.currentPrice,
                        isNepali: isNepali,
                        quantity: state.quantity,
                        availableStock: state.availableStock,
                        onQuantityChanged: (quantity) {
                          context.read<ProductDetailBloc>().add(
                            ProductDetailChangeQuantityEvent(quantity),
                          );
                        },
                      ),

                      // Divider
                      Divider(
                        height: 1.h,
                        thickness: 1,
                        color: colors.textSecondary.withOpacity(0.1),
                      ),

                      // Variant Selector
                      if (product.variants.isNotEmpty)
                        ProductVariantSelector(
                          product: product,
                          selectedSize: state.selectedSize,
                          selectedColor: state.selectedColor,
                          onSizeSelected: (size) {
                            context.read<ProductDetailBloc>().add(
                              ProductDetailSelectVariantEvent(size: size),
                            );
                          },
                          onColorSelected: (color) {
                            context.read<ProductDetailBloc>().add(
                              ProductDetailSelectVariantEvent(
                                  color: color),
                            );
                          },
                        ),

                      // Divider
                      if (product.variants.isNotEmpty)
                        Divider(
                          height: 1.h,
                          thickness: 1,
                          color: colors.textSecondary.withOpacity(0.1),
                        ),

                      // Description
                      Padding(
                        padding: EdgeInsets.all(20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.description,
                              style: AppTextStyles.h5.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              isNepali
                                  ? product.descriptionNp
                                  : product.descriptionEn,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: colors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Divider
                      Divider(
                        height: 1.h,
                        thickness: 1,
                        color: colors.textSecondary.withOpacity(0.1),
                      ),

                      // Reviews Section (Conditionally shown)
                      const ReviewsSection(),

                      // Divider
                      Divider(
                        height: 1.h,
                        thickness: 1,
                        color: colors.textSecondary.withOpacity(0.1),
                      ),

                      // Related Products
                      RelatedProducts(
                        categoryId: product.categoryId,
                        currentProductId: product.id,
                      ),

                      // Bottom spacing for slider
                      SizedBox(height: 100.h),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Slide to Cart Button
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ProductActions(),
          ),
        ],
      ),
    );
  }
}