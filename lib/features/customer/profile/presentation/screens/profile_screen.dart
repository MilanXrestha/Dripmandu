import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import '../../../../../core/localization/cubit/localization_cubit.dart';
import '../../../../../core/localization/cubit/localization_state.dart';
import '../../../../../core/resources/app_colors.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../../core/theme/cubit/theme_state.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../../../generated/assets.gen.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_event.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../../wishlist/presentation/bloc/wishlist_bloc.dart';
import '../../../wishlist/presentation/bloc/wishlist_state.dart';
import '../../../main/presentation/cubit/bottom_nav_cubit.dart';
import '../../presentation/cubit/user_profile_cubit.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    context.read<UserProfileCubit>().loadUserProfile();
  }

  // Helper method to navigate to tabs
  void _navigateToTab(BuildContext context, NavBarItem tab) {
    // First navigate to main
    context.go('/main');
    // Then switch tab
    Future.microtask(() {
      di.sl<BottomNavCubit>().getNavBarItem(tab);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: BlocBuilder<UserProfileCubit, UserProfileState>(
          builder: (context, profileState) {
            if (profileState.status == UserProfileStatus.loading) {
              return Center(
                child: CircularProgressIndicator(
                  color: colors.primary,
                ),
              );
            }

            if (profileState.status != UserProfileStatus.loaded ||
                profileState.user == null) {
              return _buildNotLoggedInView(context);
            }

            final user = profileState.user!;

            return CustomScrollView(
              slivers: [
                // App Bar
                SliverAppBar(
                  expandedHeight: 0,
                  floating: true,
                  pinned: false,
                  backgroundColor: colors.background,
                  elevation: 0,
                  title: Text(
                    l10n.profile,
                    style: AppTextStyles.h3.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),

                // Content
                SliverPadding(
                  padding: EdgeInsets.all(16.w),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Profile Header
                      ProfileHeader(
                        user: user,
                        onEditProfile: () {
                          context.push('/profile/edit');
                        },
                      ),
                      SizedBox(height: 24.h),

                      // Shopping Section
                      _buildSectionTitle(l10n.shopping, colors),
                      SizedBox(height: 12.h),

                      // Wishlist (Fixed navigation)
                      BlocBuilder<WishlistBloc, WishlistState>(
                        builder: (context, wishlistState) {
                          final wishlistCount =
                          wishlistState.status == WishlistStatus.loaded
                              ? wishlistState.wishlist.itemCount.toString()
                              : '0';

                          return ProfileMenuItem(
                            icon: Icons.favorite_outline,
                            title: l10n.myWishlist,
                            iconColor: colors.error,
                            showBadge:
                            wishlistState.status == WishlistStatus.loaded &&
                                wishlistState.wishlist.itemCount > 0,
                            badgeText: wishlistCount,
                            onTap: () {
                              _navigateToTab(context, NavBarItem.wishlist);
                            },
                          );
                        },
                      ),
                      SizedBox(height: 12.h),

                      // Cart (Fixed navigation)
                      BlocBuilder<CartBloc, CartState>(
                        builder: (context, cartState) {
                          final cartCount = cartState.status == CartStatus.loaded
                              ? cartState.cart.itemCount.toString()
                              : '0';

                          return ProfileMenuItem(
                            icon: Icons.shopping_cart_outlined,
                            title: l10n.myCart,
                            iconColor: colors.secondary,
                            showBadge: cartState.status == CartStatus.loaded &&
                                cartState.cart.itemCount > 0,
                            badgeText: cartCount,
                            onTap: () {
                              _navigateToTab(context, NavBarItem.cart);
                            },
                          );
                        },
                      ),
                      SizedBox(height: 12.h),

                      // Orders
                      ProfileMenuItem(
                        icon: Icons.shopping_bag_outlined,
                        title: l10n.myOrders,
                        iconColor: colors.success,
                        onTap: () {
                          context.push('/profile/orders');
                        },
                      ),
                      SizedBox(height: 12.h),

                      // Downloads
                      ProfileMenuItem(
                        icon: Icons.download_outlined,
                        title: l10n.myDownloads,
                        iconColor: Colors.purple,
                        onTap: () {
                          context.push('/profile/downloads');
                        },
                      ),
                      SizedBox(height: 12.h),

                      // Transactions
                      ProfileMenuItem(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.transactionHistory,
                        iconColor: Colors.orange,
                        onTap: () {
                          context.push('/profile/transactions');
                        },
                      ),
                      SizedBox(height: 24.h),

                      // Settings Section
                      _buildSectionTitle(l10n.settings, colors),
                      SizedBox(height: 12.h),

                      // Theme
                      BlocBuilder<ThemeCubit, ThemeState>(
                        builder: (context, themeState) {
                          return ProfileMenuItem(
                            icon: Icons.brightness_6_outlined,
                            title: l10n.theme,
                            subtitle: _getThemeModeName(themeState.themeType, l10n),
                            iconColor: Colors.amber,
                            onTap: () {
                              _showThemeDialog(context);
                            },
                          );
                        },
                      ),
                      SizedBox(height: 12.h),

                      // Language (Fixed to show current language)
                      BlocBuilder<LocalizationCubit, LocalizationState>(
                        builder: (context, localizationState) {
                          final isEnglish = localizationState.locale.languageCode == 'en';

                          return ProfileMenuItem(
                            icon: Icons.language_outlined,
                            title: l10n.language,
                            subtitle: isEnglish ? 'English' : 'नेपाली', // Show current language
                            iconColor: Colors.blue,
                            onTap: () {
                              _showLanguageDialog(context);
                            },
                          );
                        },
                      ),
                      SizedBox(height: 24.h),

                      // About Section
                      _buildSectionTitle(l10n.about, colors),
                      SizedBox(height: 12.h),
                      ProfileMenuItem(
                        icon: Icons.info_outline,
                        title: l10n.appInfo,
                        iconColor: Colors.teal,
                        onTap: () {
                          context.push('/profile/app-info');
                        },
                      ),
                      SizedBox(height: 12.h),
                      ProfileMenuItem(
                        icon: Icons.description_outlined,
                        title: l10n.termsConditions,
                        iconColor: Colors.indigo,
                        onTap: () {
                          context.push('/profile/terms');
                        },
                      ),
                      SizedBox(height: 12.h),
                      ProfileMenuItem(
                        icon: Icons.privacy_tip_outlined,
                        title: l10n.privacyPolicy,
                        iconColor: Colors.deepPurple,
                        onTap: () {
                          context.push('/profile/privacy');
                        },
                      ),
                      SizedBox(height: 24.h),

                      // Logout Button
                      _buildLogoutButton(context),
                      SizedBox(height: 32.h),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, AppColors colors) {
    return Text(
      title,
      style: AppTextStyles.h5.copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return InkWell(
      onTap: () => _showLogoutDialog(context),
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: colors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: colors.error.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.logout,
              color: colors.error,
              size: 24.sp,
            ),
            SizedBox(width: 12.w),
            Text(
              l10n.logout,
              style: AppTextStyles.buttonLarge.copyWith(
                color: colors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotLoggedInView(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 120.sp,
              color: colors.textSecondary.withOpacity(0.5),
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.notLoggedIn,
              style: AppTextStyles.h4.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.pleaseLogin,
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton(
              onPressed: () {
                context.go('/login');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 48.w,
                  vertical: 16.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                l10n.loginNow,
                style: AppTextStyles.buttonLarge.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final themeCubit = context.read<ThemeCubit>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          l10n.selectTheme,
          style: AppTextStyles.h5.copyWith(
            color: colors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption(
              context,
              l10n.lightMode,
              Icons.light_mode,
              ThemeType.light,
              themeCubit,
            ),
            SizedBox(height: 8.h),
            _buildThemeOption(
              context,
              l10n.darkMode,
              Icons.dark_mode,
              ThemeType.dark,
              themeCubit,
            ),
            SizedBox(height: 8.h),
            _buildThemeOption(
              context,
              l10n.systemDefault,
              Icons.brightness_auto,
              ThemeType.system,
              themeCubit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
      BuildContext context,
      String title,
      IconData icon,
      ThemeType themeType,
      ThemeCubit themeCubit,
      ) {
    final colors = context.colors;

    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        final isSelected = state.themeType == themeType;

        return InkWell(
          onTap: () {
            themeCubit.changeTheme(themeType);
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.primary.withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isSelected
                    ? colors.primary
                    : colors.textSecondary.withOpacity(0.2),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? colors.primary : colors.textSecondary,
                ),
                SizedBox(width: 16.w),
                Text(
                  title,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: isSelected ? colors.primary : colors.textPrimary,
                    fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                const Spacer(),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: colors.primary,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final localizationCubit = context.read<LocalizationCubit>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          l10n.selectLanguage,
          style: AppTextStyles.h5.copyWith(
            color: colors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // English option - just "English" with UK flag
            _buildLanguageOption(
              context,
              'English',
              const Locale('en'),
              Assets.icons.svg.icUK,
              localizationCubit,
            ),
            SizedBox(height: 12.h),
            // Nepali option - just "नेपाली" with Nepal flag
            _buildLanguageOption(
              context,
              'नेपाली',
              const Locale('ne'),
              Assets.icons.svg.icNepal,
              localizationCubit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
      BuildContext context,
      String languageName,
      Locale locale,
      SvgGenImage flagAsset,
      LocalizationCubit localizationCubit,
      ) {
    final colors = context.colors;

    return BlocBuilder<LocalizationCubit, LocalizationState>(
      builder: (context, state) {
        final isSelected = state.locale == locale;

        return InkWell(
          onTap: () {
            localizationCubit.changeLocale(locale);
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.primary.withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isSelected
                    ? colors.primary
                    : colors.textSecondary.withOpacity(0.2),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Flag icon
                SvgPicture.asset(
                  flagAsset.path,
                  width: 32.w,
                  height: 24.h,
                ),
                SizedBox(width: 16.w),
                // Language name only (no secondary text)
                Expanded(
                  child: Text(
                    languageName,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: isSelected ? colors.primary : colors.textPrimary,
                      fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: colors.primary,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (dialogContext) => BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          //  When sign out completes, navigate to login
          if (state is AuthUnauthenticated) {
            Navigator.of(dialogContext).pop(); // Close dialog
            context.go('/login');
          }
        },
        child: AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            l10n.logout,
            style: AppTextStyles.h5.copyWith(
              color: colors.textPrimary,
            ),
          ),
          content: Text(
            l10n.logoutConfirmation,
            style: AppTextStyles.bodyLarge.copyWith(
              color: colors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                l10n.cancel,
                style: AppTextStyles.buttonMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                final isLoading = state is AuthLoading;

                return ElevatedButton(
                  onPressed: isLoading ? null : () {

                    //  Clear user profile
                    context.read<UserProfileCubit>().clearUserProfile();

                    // Trigger sign out (BlocListener will handle navigation)
                    context.read<AuthBloc>().add(SignOutEvent());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: isLoading
                      ? SizedBox(
                    width: 16.w,
                    height: 16.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Text(
                    l10n.confirm,
                    style: AppTextStyles.buttonMedium.copyWith(
                      color: Colors.white,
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

  String _getThemeModeName(ThemeType themeType, AppLocalizations l10n) {
    switch (themeType) {
      case ThemeType.light:
        return l10n.lightMode;
      case ThemeType.dark:
        return l10n.darkMode;
      case ThemeType.system:
        return l10n.systemDefault;
    }
  }
}