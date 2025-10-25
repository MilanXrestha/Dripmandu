import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';

class AdminDrawer extends StatefulWidget {
  final bool isExpanded;
  final String currentRoutePath;
  final VoidCallback? onToggle;
  final Function(String)? onItemTap;

  const AdminDrawer({
    super.key,
    this.isExpanded = true,
    required this.currentRoutePath,
    this.onToggle,
    this.onItemTap,
  });

  @override
  State<AdminDrawer> createState() => _AdminDrawerState();
}

class _AdminDrawerState extends State<AdminDrawer>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {

  late final ScrollController _scrollController;
  final Map<String, double> _scrollPositions = {};

  late AnimationController _drawerAnimationController;
  late Animation<double> _drawerAnimation;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();

    _drawerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _drawerAnimation = CurvedAnimation(
      parent: _drawerAnimationController,
      curve: Curves.easeOutQuint,
    );

    _drawerAnimationController.forward();

    // Restore scroll position
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoreScrollPosition();
    });
  }

  @override
  void dispose() {
    _saveScrollPosition();
    _drawerAnimationController.dispose();
    super.dispose();
  }

  void _saveScrollPosition() {
    if (_scrollController.hasClients) {
      _scrollPositions['drawer'] = _scrollController.offset;
    }
  }

  void _restoreScrollPosition() {
    if (_scrollController.hasClients && _scrollPositions.containsKey('drawer')) {
      _scrollController.jumpTo(_scrollPositions['drawer']!);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    final drawerWidth = widget.isExpanded ? 240.w : 70.w;

    return AnimatedBuilder(
      animation: _drawerAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(-drawerWidth * (1 - _drawerAnimation.value), 0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            width: drawerWidth,
            height: double.infinity,
            decoration: BoxDecoration(
              color: isDarkMode ? colors.surface : Colors.white,
              boxShadow: [
                if (!isDarkMode)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    spreadRadius: 0,
                    offset: const Offset(0, 3),
                  ),
              ],
              border: Border(
                right: BorderSide(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.2),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              children: [
                SizedBox(height: 16.h),
                // Menu items
                Expanded(
                  child: _buildScrollableContent(l10n, isDarkMode, colors),
                ),
                // Minimal footer
                _buildDrawerFooter(context, isDarkMode, colors),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScrollableContent(AppLocalizations l10n, bool isDarkMode, dynamic colors) {
    final menuItems = _getMenuItems(l10n);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification) {
          _saveScrollPosition();
        }
        return false;
      },
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        thickness: 4.0,
        radius: Radius.circular(10.r),
        child: ListView.builder(
          controller: _scrollController,
          padding: EdgeInsets.symmetric(vertical: 8.h),
          physics: const BouncingScrollPhysics(),
          itemCount: menuItems.length,
          itemBuilder: (context, index) {
            final section = menuItems[index];
            return _buildMenuSection(section, isDarkMode, colors);
          },
        ),
      ),
    );
  }

  Widget _buildMenuSection(MenuSection section, bool isDarkMode, dynamic colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.isExpanded)
          Padding(
            padding: EdgeInsets.only(left: 16.w, top: 16.h, bottom: 8.h),
            child: Text(
              section.title,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: isDarkMode
                    ? Colors.white.withOpacity(0.5)
                    : Colors.black.withOpacity(0.5),
                letterSpacing: 1.w,
              ),
            ),
          ),
        ...section.items.map((item) => _buildMenuItem(
          context,
          item,
          isDarkMode,
          colors,
        )).toList(),
        if (section != _getMenuItems(AppLocalizations.of(context)!).last)
          Container(
            margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
            height: 1,
            color: isDarkMode
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.withOpacity(0.2),
          ),
      ],
    );
  }

  Widget _buildMenuItem(
      BuildContext context,
      MenuItem item,
      bool isDarkMode,
      dynamic colors,
      ) {
    final bool isSelected = widget.currentRoutePath.startsWith(item.route);

    if (widget.isExpanded) {
      // EXPANDED DRAWER LAYOUT
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          child: InkWell(
            onTap: () {
              if (widget.onItemTap != null && item.route != widget.currentRoutePath) {
                widget.onItemTap!(item.route);
              }
            },
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              height: 48.h,
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.primary.withOpacity(isDarkMode ? 0.1 : 0.05)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8.r),
                border: isSelected
                    ? Border.all(
                  color: colors.primary.withOpacity(0.5),
                  width: 1.5,
                )
                    : null,
              ),
              child: Stack(
                children: [
                  // Positioned icon
                  Positioned(
                    left: 12.w,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: SvgPicture.asset(
                        item.svgIcon.path,
                        width: 21.w,
                        height: 21.h,
                        colorFilter: ColorFilter.mode(
                          isSelected
                              ? colors.primary
                              : isDarkMode
                              ? Colors.white.withOpacity(0.9)
                              : colors.textPrimary,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),

                  // Positioned text
                  Positioned(
                    left: 44.w,
                    right: 8.w,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Container(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected
                                ? colors.primary
                                : isDarkMode
                                ? Colors.white.withOpacity(0.9)
                                : colors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      // COLLAPSED DRAWER LAYOUT
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        child: Tooltip(
          message: item.title,
          preferBelow: false,
          verticalOffset: 20,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8.r),
            child: InkWell(
              onTap: () {
                if (widget.onItemTap != null && item.route != widget.currentRoutePath) {
                  widget.onItemTap!(item.route);
                }
              },
              borderRadius: BorderRadius.circular(8.r),
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.primary.withOpacity(isDarkMode ? 0.1 : 0.05)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.r),
                  border: isSelected
                      ? Border.all(
                    color: colors.primary.withOpacity(0.5),
                    width: 1.5,
                  )
                      : null,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    item.svgIcon.path,
                    width: 21.w,
                    height: 21.h,
                    colorFilter: ColorFilter.mode(
                      isSelected
                          ? colors.primary
                          : isDarkMode
                          ? Colors.white.withOpacity(0.9)
                          : colors.textPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildDrawerFooter(BuildContext context, bool isDarkMode, dynamic colors) {
    // Minimal footer with just a spacer for visual balance
    return Container(
      height: 16.h,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDarkMode
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
    );
  }

  List<MenuSection> _getMenuItems(AppLocalizations l10n) {
    return [
      MenuSection(
        title: l10n.main ?? 'MAIN',
        items: [
          MenuItem(
            svgIcon: Assets.icons.svg.icDashboard,
            title: l10n.dashboard ?? 'Dashboard',
            route: '/admin/dashboard',
          ),
        ],
      ),
      MenuSection(
        title: l10n.inventory ?? 'INVENTORY',
        items: [
          MenuItem(
            svgIcon: Assets.icons.svg.icCategory,
            title: l10n.categories ?? 'Categories',
            route: '/admin/categories',
          ),
          MenuItem(
            svgIcon: Assets.icons.svg.icProduct,
            title: l10n.products ?? 'Products',
            route: '/admin/products',
          ),
          MenuItem(
            svgIcon: Assets.icons.svg.icCarousel,
            title: l10n.banners ?? 'Banners',
            route: '/admin/banners',
          ),
          MenuItem(
            svgIcon: Assets.icons.svg.icShorts,
            title: l10n.shorts ?? 'Shorts',
            route: '/admin/shorts',
          ),
        ],
      ),
      MenuSection(
        title: (l10n.sales ?? 'SALES') + ' & ' + (l10n.users ?? 'USERS'),
        items: [
          MenuItem(
            svgIcon: Assets.icons.svg.icShoppingBag,
            title: l10n.orders ?? 'Orders',
            route: '/admin/orders',
          ),
          MenuItem(
            svgIcon: Assets.icons.svg.icUsers,
            title: l10n.users ?? 'Users',
            route: '/admin/users',
          ),
          MenuItem(
            svgIcon: Assets.icons.svg.icStar,
            title: l10n.reviews ?? 'Reviews',
            route: '/admin/reviews',
          ),
          MenuItem(
            svgIcon: Assets.icons.svg.icTransaction,
            title: l10n.transactions ?? 'Transactions',
            route: '/admin/transactions',
          ),
        ],
      ),
      MenuSection(
        title: l10n.analytics ?? 'ANALYTICS',
        items: [
          MenuItem(
            svgIcon: Assets.icons.svg.icAnalytics,
            title: l10n.reports ?? 'Reports',
            route: '/admin/reports',
          ),
          MenuItem(
            svgIcon: Assets.icons.svg.icNotification,
            title: l10n.notifications ?? 'Notifications',
            route: '/admin/notifications',
          ),
        ],
      ),
      MenuSection(
        title: l10n.settings ?? 'SETTINGS',
        items: [
          MenuItem(
            svgIcon: Assets.icons.svg.icSettings,
            title: l10n.settings ?? 'Settings',
            route: '/admin/settings',
          ),
        ],
      ),
    ];
  }
}

class MenuSection {
  final String title;
  final List<MenuItem> items;

  MenuSection({required this.title, required this.items});
}

class MenuItem {
  final SvgGenImage svgIcon;
  final String title;
  final String route;
  final String? badge;

  MenuItem({
    required this.svgIcon,
    required this.title,
    required this.route,
    this.badge,
  });
}