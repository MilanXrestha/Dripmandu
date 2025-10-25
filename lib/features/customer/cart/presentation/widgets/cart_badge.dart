import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../main/presentation/cubit/bottom_nav_cubit.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_state.dart';

class CartBadge extends StatelessWidget {
  final bool switchTab;

  const CartBadge({
    super.key,
    this.switchTab = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            if (switchTab) {
              // Pop current screen first (if not on main screen)
              if (Navigator.of(context).canPop()) {
                context.pop();
              }
              // Use DI singleton to switch tab
              Future.microtask(() {
                di.sl<BottomNavCubit>().getNavBarItem(NavBarItem.cart);
              });
            } else {
              // Navigate to cart screen (full page)
              context.push('/cart');
            }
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
            child: Stack(
              children: [
                // Bag Icon (Outline)
                Center(
                  child: SvgPicture.asset(
                    Assets.icons.svg.icBagOutline.path,
                    width: 20.r,
                    height: 20.r,
                    colorFilter: ColorFilter.mode(
                      context.colors.textPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),

                // Badge - Black & White theme
                if (state.cart.itemCount > 0)
                  Positioned(
                    right: 1.r,
                    top: 1.r,
                    child: Container(
                      padding: EdgeInsets.all(3.r),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.white : Colors.black,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDarkMode
                              ? const Color(0xFF1A1D22)
                              : context.colors.surface,
                          width: 1.5,
                        ),
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16.r,
                        minHeight: 16.r,
                      ),
                      child: Center(
                        child: Text(
                          state.cart.itemCount > 9
                              ? '9+'
                              : '${state.cart.itemCount}',
                          style: TextStyle(
                            color: isDarkMode ? Colors.black : Colors.white,
                            fontSize: state.cart.itemCount > 9 ? 8.sp : 9.sp,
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
          ),
        );
      },
    );
  }
}