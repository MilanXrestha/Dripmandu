import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:quick_cart/features/admin/authentication/presentation/bloc/auth_event.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/cubit/localization_cubit.dart';
import '../../../../../core/localization/cubit/localization_state.dart';
import '../../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../../core/theme/cubit/theme_state.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../dashboard/presentation/bloc/dashboard_event.dart';
import '../../../dashboard/presentation/bloc/dashboard_state.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../../../dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../../shared/presentation/widgets/admin_drawer.dart';
import '../../../shared/presentation/widgets/action_button.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';

// Global drawer state that persists across rebuilds and navigation
class DrawerController {
  static final ValueNotifier<bool> isExpanded = ValueNotifier<bool>(true);

  static void toggle() {
    isExpanded.value = !isExpanded.value;
  }
}

class AdminMainScreen extends StatefulWidget {
  final Widget child;
  final String currentPath;

  const AdminMainScreen({
    super.key,
    required this.child,
    required this.currentPath,
  });

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen>
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _appBarAnimationController;
  late Animation<double> _appBarAnimation;

  // Keep track of previous path to prevent unnecessary rebuilds
  late String _previousPath;

  @override
  void initState() {
    super.initState();
    _previousPath = widget.currentPath;

    _appBarAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _appBarAnimation = CurvedAnimation(
      parent: _appBarAnimationController,
      curve: Curves.easeOutQuint,
    );
    _appBarAnimationController.forward();
  }

  @override
  void didUpdateWidget(AdminMainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update state if path changed
    if (_previousPath != widget.currentPath) {
      _previousPath = widget.currentPath;
    }
  }

  @override
  void dispose() {
    _appBarAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        final bool isDesktop = sizingInformation.isDesktop;

        return Scaffold(
          key: _scaffoldKey,
          appBar: _buildModernAppBar(context, l10n, isDesktop),
          drawer: isDesktop
              ? null
              : AdminDrawer(
            isExpanded: true,
            currentRoutePath: widget.currentPath,
            onItemTap: (route) {
              if (route != widget.currentPath) {
                context.go(route);
                _scaffoldKey.currentState?.closeDrawer();
              }
            },
          ),
          body: Container(
            color: colors.background,
            child: Row(
              children: [
                // Persistent Desktop Drawer with key for maintaining state
                if (isDesktop)
                  ValueListenableBuilder<bool>(
                    valueListenable: DrawerController.isExpanded,
                    builder: (context, isExpanded, child) {
                      return AdminDrawer(
                        key: const ValueKey('desktop_drawer'),
                        isExpanded: isExpanded,
                        currentRoutePath: widget.currentPath,
                        onItemTap: (route) {
                          if (route != widget.currentPath) {
                            context.go(route);
                          }
                        },
                      );
                    },
                  ),

                // Main Content Area with better state preservation
                Expanded(
                  child: KeyedSubtree(
                    key: ValueKey<String>(widget.currentPath),
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildModernAppBar(
      BuildContext context, AppLocalizations l10n, bool isDesktop) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;
    final isDashboard = widget.currentPath.startsWith('/admin/dashboard');
    final auth = context.watch<AuthBloc>();
    final userName = auth.currentUser?.fullName ?? 'Admin User';
    final userEmail = auth.currentUser?.email ?? 'admin@example.com';

    return PreferredSize(
      preferredSize: Size.fromHeight(64.h),
      child: AnimatedBuilder(
        animation: _appBarAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, -50 * (1 - _appBarAnimation.value)),
            child: Opacity(
              opacity: _appBarAnimation.value,
              child: AppBar(
                elevation: 0,
                backgroundColor: isDarkMode ? colors.surface : Colors.white,
                surfaceTintColor: Colors.transparent,
                scrolledUnderElevation: 0,
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    boxShadow: [
                      if (!isDarkMode)
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 0,
                          offset: const Offset(0, 1),
                        ),
                    ],
                  ),
                ),
                leading: Padding(
                  padding: EdgeInsets.only(left: 8.w),
                  child: Center(
                    child: isDesktop
                        ? ValueListenableBuilder<bool>(
                      valueListenable: DrawerController.isExpanded,
                      builder: (context, isExpanded, child) {
                        return ActionButton(
                          onTap: DrawerController.toggle,
                          tooltip: isExpanded ? 'Collapse Menu' : 'Expand Menu',
                          icon: AnimatedRotation(
                            turns: isExpanded ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 300),
                            child: Icon(
                              isExpanded
                                  ? Icons.menu_open_rounded
                                  : Icons.menu_rounded,
                              color: colors.textPrimary,
                              size: 22.sp,
                            ),
                          ),
                        );
                      },
                    )
                        : ActionButton(
                      onTap: () => _scaffoldKey.currentState?.openDrawer(),
                      tooltip: 'Open Menu',
                      icon: Icon(
                        Icons.menu_rounded,
                        color: colors.textPrimary,
                        size: 22.sp,
                      ),
                    ),
                  ),
                ),
                title: _buildDynamicTitle(context),
                centerTitle: false,
                actions: [
                  if (isDashboard)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Center(
                        child: _buildRefreshButton(context),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Center(
                      child: _buildThemeToggle(context, l10n),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Center(
                      child: _buildLanguageToggle(context),
                    ),
                  ),
                  // Admin profile with logout option
                  Padding(
                    padding: EdgeInsets.only(left: 8.w, right: 16.w),
                    child: Center(
                      child: _buildProfileWithLogout(context, userName, userEmail),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileWithLogout(BuildContext context, String userName, String userEmail) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return PopupMenuButton<String>(
      offset: Offset(0, 50.h),
      position: PopupMenuPosition.under,
      tooltip: 'Profile & Options',
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      itemBuilder: (context) => [
        // Profile header (non-clickable)
        PopupMenuItem<String>(
          enabled: false,
          height: 60.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      userName,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      userEmail,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.7)
                            : Colors.black.withOpacity(0.6),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Divider
        PopupMenuItem<String>(
          enabled: false,
          height: 1.h,
          padding: EdgeInsets.zero,
          child: Divider(
            height: 1.h,
            thickness: 1.h,
            color: isDarkMode
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.withOpacity(0.2),
          ),
        ),

        // Profile settings
        PopupMenuItem<String>(
          value: 'profile',
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 20.sp,
                color: colors.textPrimary,
              ),
              SizedBox(width: 12.w),
              Text(
                'Profile Settings',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),

        // Account settings
        PopupMenuItem<String>(
          value: 'account',
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              Icon(
                Icons.settings_outlined,
                size: 20.sp,
                color: colors.textPrimary,
              ),
              SizedBox(width: 12.w),
              Text(
                'Account Settings',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),

        // Divider
        PopupMenuItem<String>(
          enabled: false,
          height: 1.h,
          padding: EdgeInsets.zero,
          child: Divider(
            height: 1.h,
            thickness: 1.h,
            color: isDarkMode
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.withOpacity(0.2),
          ),
        ),

        // Logout option
        PopupMenuItem<String>(
          value: 'logout',
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              Icon(
                Icons.logout_rounded,
                size: 20.sp,
                color: Colors.red,
              ),
              SizedBox(width: 12.w),
              Text(
                'Logout',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'profile':
            context.go('/admin/profile');
            break;
          case 'account':
          // Navigate to account settings
            context.go('/admin/settings');
            break;
          case 'logout':
            _showLogoutDialog(context);
            break;
        }
      },
      child: Container(
        height: 40.h,
        width: 40.h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.primary,
          border: Border.all(
            color: isDarkMode
                ? Colors.white.withOpacity(0.2)
                : Colors.grey.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18.sp,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDynamicTitle(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    String title = _getTitleFromRoute(widget.currentPath, l10n);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        title,
        key: ValueKey(title),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
          fontSize: 20.sp,
        ),
      ),
    );
  }

  String _getTitleFromRoute(String route, AppLocalizations l10n) {
    if (route.startsWith('/admin/dashboard')) return l10n.dashboard ?? 'Dashboard';
    if (route.startsWith('/admin/categories')) return l10n.categories ?? 'Categories';
    if (route.startsWith('/admin/products')) return l10n.products ?? 'Products';
    if (route.startsWith('/admin/banners')) return l10n.banners ?? 'Banners';
    if (route.startsWith('/admin/shorts')) return l10n.shorts ?? 'Shorts';
    if (route.startsWith('/admin/orders')) return l10n.orders ?? 'Orders';
    if (route.startsWith('/admin/users')) return l10n.users ?? 'Users';
    if (route.startsWith('/admin/reviews')) return l10n.reviews ?? 'Reviews';
    if (route.startsWith('/admin/transactions')) return l10n.transactions ?? 'Transactions';
    if (route.startsWith('/admin/reports')) return l10n.reports ?? 'Reports';
    if (route.startsWith('/admin/notifications')) return l10n.notifications ?? 'Notifications';
    if (route.startsWith('/admin/settings')) return l10n.settings ?? 'Settings';
    if (route.startsWith('/admin/profile')) return l10n.profileSettings ?? 'Profile Settings';
    return 'Admin Panel';
  }

  Widget _buildRefreshButton(BuildContext context) {
    return BlocBuilder<AdminDataBloc, AdminDataState>(
      builder: (context, adminState) {
        return BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, dashboardState) {
            final isLoading = adminState.isDashboardLoading ||
                dashboardState.status == DashboardStatus.loading;

            return ActionButton(
              onTap: () => _triggerDashboardRefresh(context),
              isLoading: isLoading,
              tooltip: 'Refresh Dashboard',
              icon: Icon(
                Icons.refresh_rounded,
                color: context.colors.textPrimary,
                size: 22.sp,
              ),
            );
          },
        );
      },
    );
  }

  void _triggerDashboardRefresh(BuildContext context) {
    if (!mounted) return;

    final colors = context.colors;

    context.read<AdminDataBloc>().add(RefreshDashboardDataEvent());
    context.read<DashboardBloc>().add(RefreshDashboardEvent());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.refresh_rounded, color: Colors.white, size: 18.sp),
              SizedBox(width: 8.w),
              const Text('Refreshing dashboard data...'),
            ],
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: colors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
      );
    }
  }

  Widget _buildThemeToggle(BuildContext context, AppLocalizations l10n) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return ActionButton(
          onTap: () {
            final nextTheme = state.themeType == ThemeType.dark
                ? ThemeType.light
                : ThemeType.dark;
            context.read<ThemeCubit>().changeTheme(nextTheme);
          },
          tooltip: state.themeType == ThemeType.dark ? 'Light Mode' : 'Dark Mode',
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              state.themeType == ThemeType.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              key: ValueKey(state.themeType),
              color: context.colors.textPrimary,
              size: 22.sp,
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageToggle(BuildContext context) {
    return BlocBuilder<LocalizationCubit, LocalizationState>(
      builder: (context, state) {
        final isEnglish = state.locale.languageCode == 'en';
        final displayText = isEnglish ? 'नेपाली' : 'English';
        final flag = isEnglish ? Assets.icons.svg.icNepal : Assets.icons.svg.icUK;

        return ActionButton(
          width: 110.w,
          onTap: () {
            final newLocale = isEnglish ? const Locale('ne') : const Locale('en');
            context.read<LocalizationCubit>().changeLocale(newLocale);
          },
          tooltip: 'Change Language',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                flag.path,
                width: 22.w,
                height: 22.h,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  displayText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: isDarkMode ? colors.surface : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Container(
            width: 360.w,
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64.w,
                  height: 64.w,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.red.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.logout_rounded,
                    color: Colors.red,
                    size: 28.sp,
                  ),
                ),
                SizedBox(height: 20.h),

                Text(
                  l10n.logout ?? 'Logout?',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),

                Text(
                  'Are you sure you want to logout from your admin account?',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.8)
                        : Colors.black.withOpacity(0.7),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24.h),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDarkMode
                              ? Colors.white.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.15),
                          foregroundColor: isDarkMode ? Colors.white : Colors.black,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            side: BorderSide(
                              color: isDarkMode
                                  ? Colors.white.withOpacity(0.1)
                                  : Colors.grey.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Text(
                          l10n.cancel ?? 'Cancel',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.of(dialogContext).pop();

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.logout_rounded, color: Colors.white, size: 18.sp),
                                  SizedBox(width: 8.w),
                                  const Text('Logging out...'),
                                ],
                              ),
                              duration: const Duration(seconds: 1),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                          );

                          context.read<AuthBloc>().add(LogoutEvent());
                          await Future.delayed(const Duration(milliseconds: 300));

                          if (context.mounted) {
                            context.go('/admin/login');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: Text(
                          l10n.logout ?? 'Logout',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}