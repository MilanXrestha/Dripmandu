import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../main/presentation/cubit/bottom_nav_cubit.dart';
import '../bloc/wishlist_bloc.dart';
import '../bloc/wishlist_state.dart';

/// Wishlist badge widget displaying item count
/// Can either switch to wishlist tab or navigate to full wishlist screen
/// Shows heart icon with notification badge for item count
class WishlistBadge extends StatelessWidget {
  final bool switchTab;

  const WishlistBadge({
    super.key,
    this.switchTab = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<WishlistBloc, WishlistState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            if (switchTab) {
              // Pop current screen if navigation stack exists
              if (Navigator.of(context).canPop()) {
                context.pop();
              }
              // Switch to wishlist tab using dependency injection singleton
              Future.microtask(() {
                di.sl<BottomNavCubit>().getNavBarItem(NavBarItem.wishlist);
              });
            } else {
              // Navigate to full wishlist screen
              context.push('/wishlist');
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
                // Heart icon - always outline style
                Center(
                  child: Icon(
                    Icons.favorite_border,
                    size: 20.r,
                    color: context.colors.textPrimary,
                  ),
                ),

                // Item count badge - only shown when wishlist has items
                if (state.wishlist.itemCount > 0)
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
                          state.wishlist.itemCount > 9
                              ? '9+'
                              : '${state.wishlist.itemCount}',
                          style: TextStyle(
                            color: isDarkMode ? Colors.black : Colors.white,
                            fontSize: state.wishlist.itemCount > 9 ? 8.sp : 9.sp,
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