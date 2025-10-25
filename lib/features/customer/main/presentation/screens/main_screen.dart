import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../explore/presentation/screens/explore_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../shorts/presentation/screens/shorts_screen.dart';
import '../../../shorts/presentation/bloc/shorts/shorts_bloc.dart'; // ADD
import '../../../shorts/presentation/bloc/shorts/shorts_event.dart'; // ADD
import '../../../wishlist/presentation/screens/wishlist_screen.dart';
import '../../../wishlist/presentation/bloc/wishlist_bloc.dart';
import '../../../wishlist/presentation/bloc/wishlist_event.dart';
import '../bloc/customer_data_bloc.dart';
import '../../../profile/presentation/cubit/user_profile_cubit.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../bloc/customer_data_event.dart';
import '../bloc/customer_data_state.dart';
import '../cubit/bottom_nav_cubit.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late final WishlistBloc _wishlistBloc;
  late final CartBloc _cartBloc;
  late final ShortsBloc _shortsBloc; // ADD
  DateTime? _lastBackPressed;

  @override
  void initState() {
    super.initState();

    _wishlistBloc = di.sl<WishlistBloc>();
    _wishlistBloc.add(const WishlistLoadEvent());

    _cartBloc = di.sl<CartBloc>();
    _cartBloc.add(const CartLoadEvent());

    // START LOADING SHORTS IMMEDIATELY
    _shortsBloc = di.sl<ShortsBloc>();
    _shortsBloc.add(const ShortsLoadEvent());

    _initializeData();
  }

  void _initializeData() {
    if (di.sl<CustomerDataBloc>().state.status == CustomerDataStatus.initial) {
      di.sl<CustomerDataBloc>().add(const InitializeCustomerDataEvent());
    }

    di.sl<UserProfileCubit>().loadUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final l10n = AppLocalizations.of(context)!;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: di.sl<CustomerDataBloc>()),
        BlocProvider.value(value: di.sl<UserProfileCubit>()),
        BlocProvider.value(value: _wishlistBloc),
        BlocProvider.value(value: _cartBloc),
        BlocProvider.value(value: _shortsBloc), // ADD
        BlocProvider.value(value: di.sl<BottomNavCubit>()),
      ],
      child: BlocBuilder<BottomNavCubit, NavBarItem>(
        builder: (context, state) {
          final currentIndex = state.index;

          return PopScope(
            canPop: false,
            onPopInvoked: (didPop) async {
              if (didPop) return;
              await _onWillPop(context, currentIndex);
            },
            child: Scaffold(
              body: IndexedStack(
                index: currentIndex,
                children: [
                  const HomeScreen(key: PageStorageKey('home_screen')),
                  const ExploreScreen(key: PageStorageKey('explore_screen')),
                  ShortsScreen(
                    key: const PageStorageKey('shorts_screen'),
                    isActiveTab: currentIndex == 2,
                  ),
                  const CartScreen(key: PageStorageKey('cart_screen')),
                  const WishlistScreen(key: PageStorageKey('wishlist_screen')),
                ],
              ),
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -1),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15.r),
                    topRight: Radius.circular(15.r),
                  ),
                  child: BottomNavigationBar(
                    currentIndex: currentIndex,
                    onTap: (index) {
                      if (index == currentIndex) {
                        _refreshCurrentTab(index);
                      }

                      di.sl<BottomNavCubit>().getNavBarItem(NavBarItem.values[index]);
                    },
                    type: BottomNavigationBarType.fixed,
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    selectedItemColor: Theme.of(context).primaryColor,
                    unselectedItemColor: Colors.grey,
                    showSelectedLabels: true,
                    showUnselectedLabels: true,
                    elevation: 8,
                    items: [
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.home_outlined),
                        activeIcon: const Icon(Icons.home),
                        label: l10n.home,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.explore_outlined),
                        activeIcon: const Icon(Icons.explore),
                        label: l10n.explore,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.play_circle_outline),
                        activeIcon: const Icon(Icons.play_circle_fill),
                        label: l10n.shorts,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.shopping_bag_outlined),
                        activeIcon: const Icon(Icons.shopping_bag),
                        label: l10n.cart,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.favorite_border_outlined),
                        activeIcon: const Icon(Icons.favorite),
                        label: l10n.wishlist,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _onWillPop(BuildContext context, int currentIndex) async {
    if (currentIndex != 0) {
      di.sl<BottomNavCubit>().getNavBarItem(NavBarItem.home);
      return;
    }

    final shouldExit = await _showExitDialog(context);
    if (shouldExit == true) {
      SystemNavigator.pop();
    }
  }

  Future<bool?> _showExitDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.exit_to_app_rounded,
                color: context.colors.textPrimary,
                size: 22.r,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                l10n.exitApp,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: context.colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          l10n.exitAppConfirmation,
          style: TextStyle(
            fontSize: 14.sp,
            color: context.colors.textSecondary,
            height: 1.5,
          ),
        ),
        actionsPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: Text(
              l10n.cancel,
              style: TextStyle(
                color: context.colors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDarkMode ? Colors.white : Colors.black,
              foregroundColor: isDarkMode ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              elevation: 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.logout_rounded, size: 18.r),
                SizedBox(width: 6.w),
                Text(
                  l10n.exit,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _refreshCurrentTab(int index) {
    final customerDataBloc = di.sl<CustomerDataBloc>();
    di.sl<UserProfileCubit>().refreshUserProfile();

    switch (index) {
      case 0: // Home
        customerDataBloc.add(const RefreshBannersEvent());
        customerDataBloc.add(const RefreshCategoriesEvent());
        customerDataBloc.add(const RefreshFeaturedProductsEvent());
        break;
      case 1: // Explore
        customerDataBloc.add(const RefreshCategoriesEvent());
        break;
      case 2: // Shorts - ADD
        _shortsBloc.add(const ShortsLoadEvent());
        break;
      case 3: // Cart
        _cartBloc.add(const CartRefreshEvent());
        break;
      case 4: // Wishlist
        _wishlistBloc.add(const WishlistRefreshEvent());
        break;
    }
  }
}