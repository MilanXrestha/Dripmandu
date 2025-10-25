import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../main/presentation/cubit/bottom_nav_cubit.dart';
import '../bloc/product_detail/product_detail_bloc.dart';
import '../bloc/product_detail/product_detail_state.dart';
import 'slide_to_cart_button.dart';

class ProductActions extends StatelessWidget {
  const ProductActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider.value(
      value: di.sl<CartBloc>(),
      child: BlocBuilder<ProductDetailBloc, ProductDetailState>(
        builder: (context, state) {
          final canAddToCart = state.product != null &&
              state.availableStock > 0 &&
              state.quantity > 0;

          final isNepali =
              Localizations.localeOf(context).languageCode == 'ne';
          final productName = isNepali && state.product != null
              ? state.product!.nameNp
              : state.product?.nameEn ?? '';

          return Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            child: SafeArea(
              child: SlideToCartButton(
                isDarkMode: isDarkMode,
                text: isNepali ? 'कार्टमा थप्नुहोस्' : 'Add to Cart',
                enabled: canAddToCart,
                onSlideComplete: () {
                  if (canAddToCart) {
                    di.sl<CartBloc>().add(
                      CartAddItemEvent(
                        productId: state.product!.id,
                        variantId: state.selectedVariantId,
                        quantity: state.quantity,
                        size: state.selectedSize,
                        color: state.selectedColor,
                      ),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '$productName ${isNepali ? 'कार्टमा थपियो' : 'added to cart'}!',
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.green.shade600,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        margin: EdgeInsets.all(16.w),
                        action: SnackBarAction(
                          label: isNepali ? 'हेर्नुहोस्' : 'View Cart',
                          textColor: Colors.white,
                          onPressed: () {
                            Navigator.of(context).pop();
                            di.sl<BottomNavCubit>()
                                .getNavBarItem(NavBarItem.cart);
                          },
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }
}