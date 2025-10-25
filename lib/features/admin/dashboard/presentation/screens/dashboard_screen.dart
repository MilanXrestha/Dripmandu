import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/app_localizations.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../orders/domain/entities/order_entity.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../widgets/dashboard_stats_card.dart';
import '../widgets/dashboard_shimmer.dart';
import '../widgets/revenue_chart.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../../../../core/utils/number_format_utils.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _statsAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _statsAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _statsAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _statsAnimation = CurvedAnimation(
      parent: _statsAnimationController,
      curve: Curves.easeOutQuint,
    );

    _animationController.forward();
    _statsAnimationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adminDataState = context.read<AdminDataBloc>().state;
      final dashboardState = context.read<DashboardBloc>().state;

      if (!adminDataState.isInitialized ||
          adminDataState.dashboardData == null) {
        context.read<AdminDataBloc>().add(RefreshDashboardDataEvent());
      } else if (!dashboardState.isInitialized) {
        context.read<DashboardBloc>().add(
          SetDashboardDataEvent(adminDataState.dashboardData!),
        );
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _statsAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return BlocListener<AdminDataBloc, AdminDataState>(
      listenWhen: (previous, current) =>
      previous.dashboardData != current.dashboardData,
      listener: (context, adminState) {
        if (adminState.dashboardData != null) {
          context.read<DashboardBloc>().add(
            SetDashboardDataEvent(adminState.dashboardData!),
          );
        }
      },
      child: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              context.read<AdminDataBloc>().add(RefreshDashboardDataEvent());
              context.read<DashboardBloc>().add(RefreshDashboardEvent());
              await Future.delayed(const Duration(milliseconds: 1500));
            },
            color: colors.primary,
            child: Container(
              color: colors.background,
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: Transform.translate(
                      offset: Offset(0, _slideAnimation.value),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(24.w),
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDashboardHeader(context, l10n),
                            SizedBox(height: 32.h),
                            state.status == DashboardStatus.loading ||
                                state.dashboardData == null
                                ? DashboardShimmer()
                                : _buildDashboardContent(context, state, l10n),
                            SizedBox(height: 40.h),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDashboardContent(
      BuildContext context,
      DashboardState state,
      AppLocalizations l10n,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatsGrid(context, state, l10n),
        SizedBox(height: 32.h),
        _buildOrderStatusSection(context, state, l10n),
        SizedBox(height: 32.h),
        _buildRevenueChartSection(context, state, l10n),
      ],
    );
  }

  Widget _buildDashboardHeader(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final dateString = DateFormat('EEEE, MMMM d, yyyy').format(now);
    final timeString = DateFormat('h:mm a').format(now);

    return Container(
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withOpacity(0.15)
              : Colors.grey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dashboardOverview ?? 'Dashboard Overview',
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  dateString,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.schedule_rounded, color: Colors.white, size: 18.sp),
                SizedBox(width: 8.w),
                Text(
                  timeString,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(
      BuildContext context,
      DashboardState state,
      AppLocalizations l10n,
      ) {
    return BlocBuilder<AdminDataBloc, AdminDataState>(
      builder: (context, adminState) {
        final statsData = _getStatsDataWithCorrectCounts(
          l10n,
          state.dashboardData!,
          adminState,
        );

        return ResponsiveBuilder(
          builder: (context, sizingInformation) {
            int crossAxisCount;
            double childAspectRatio;

            if (sizingInformation.isDesktop) {
              crossAxisCount = 4;
              childAspectRatio = 1.3;
            } else if (sizingInformation.isTablet) {
              crossAxisCount = 3;
              childAspectRatio = 1.4;
            } else {
              crossAxisCount = 2;
              childAspectRatio = 1.3;
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 20.w,
                mainAxisSpacing: 20.h,
                childAspectRatio: childAspectRatio,
              ),
              itemCount: statsData.length,
              itemBuilder: (context, index) {
                final data = statsData[index];

                return DashboardStatsCard(
                  title: data['title'] as String,
                  value: data['value'] as String,
                  svgIcon: data['svgIcon'] as SvgGenImage?,
                  materialIcon: data['materialIcon'] as IconData?,
                  color: data['color'] as Color,
                  onTap: data['onTap'] as VoidCallback,
                  isMaterialIcon: data['isMaterialIcon'] as bool,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildOrderStatusSection(BuildContext context, DashboardState state, AppLocalizations l10n) {
    final colors = context.colors;
    final orderStatusCounts = state.dashboardData!.orderStatusCounts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.orderStatus ?? 'Order Status Overview',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 20.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final containerWidth = constraints.maxWidth;
            final cardWidth = (containerWidth - (5 * 12.w)) / 6;

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatusCard(
                  context: context,
                  title: 'Pending',
                  count: orderStatusCounts.pending,
                  color: Colors.orange,
                  icon: Assets.icons.svg.icPending,
                  colors: colors,
                  width: cardWidth,
                  onTap: () => context.go('/admin/orders?status=pending'),
                ),
                _buildStatusCard(
                  context: context,
                  title: 'Processing',
                  count: orderStatusCounts.processing,
                  color: Colors.blue,
                  icon: Assets.icons.svg.icProcessing,
                  colors: colors,
                  width: cardWidth,
                  onTap: () => context.go('/admin/orders?status=processing'),
                ),
                _buildStatusCard(
                  context: context,
                  title: 'Shipped',
                  count: orderStatusCounts.shipped,
                  color: Colors.indigo,
                  icon: Assets.icons.svg.icShipped,
                  colors: colors,
                  width: cardWidth,
                  onTap: () => context.go('/admin/orders?status=shipped'),
                ),
                _buildStatusCard(
                  context: context,
                  title: 'Delivered',
                  count: orderStatusCounts.delivered,
                  color: Colors.green,
                  icon: Assets.icons.svg.icDelivered,
                  colors: colors,
                  width: cardWidth,
                  onTap: () => context.go('/admin/orders?status=delivered'),
                ),
                _buildStatusCard(
                  context: context,
                  title: 'Cancelled',
                  count: orderStatusCounts.cancelled,
                  color: Colors.red,
                  icon: Assets.icons.svg.icCancelled,
                  colors: colors,
                  width: cardWidth,
                  onTap: () => context.go('/admin/orders?status=cancelled'),
                ),
                _buildStatusCard(
                  context: context,
                  title: 'Returned',
                  count: orderStatusCounts.returned,
                  color: Colors.purple,
                  icon: Assets.icons.svg.icReturned,
                  colors: colors,
                  width: cardWidth,
                  onTap: () => context.go('/admin/orders?status=returned'),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatusCard({
    required BuildContext context,
    required String title,
    required int count,
    required Color color,
    required SvgGenImage icon,
    required dynamic colors,
    required double width,
    required VoidCallback onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: isDarkMode ? colors.surface : Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              if (!isDarkMode)
                BoxShadow(
                  color: color.withOpacity(0.15),
                  blurRadius: 8,
                  spreadRadius: 0,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10.r),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: SvgPicture.asset(
                  icon.path,
                  width: 16.w,
                  height: 16.h,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.9)
                      : colors.textPrimary.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRevenueChartSection(
      BuildContext context,
      DashboardState state,
      AppLocalizations l10n,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final salesData = state.dashboardData?.salesData ?? [];

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withOpacity(0.15)
              : Colors.grey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: colors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.trending_up_rounded,
                      size: 24.w,
                      color: colors.primary,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.revenueOverview ?? 'Revenue Chart',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Sales performance over time',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              _buildActionButton(
                onPressed: () => context.go('/admin/reports'),
                icon: Icons.assessment_rounded,
                label: l10n.viewAnalytics ?? 'View Reports',
                colors: colors,
              ),
            ],
          ),
          SizedBox(height: 24.h),
          Container(
            height: 300.h,
            child: salesData.isNotEmpty
                ? RevenueChart(salesData: salesData)
                : _buildEmptyChart(context),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChart(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_rounded,
            size: 64.sp,
            color: colors.textSecondary.withOpacity(0.5),
          ),
          SizedBox(height: 16.h),
          Text(
            'No revenue data available',
            style: TextStyle(
              fontSize: 16.sp,
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Revenue chart will appear when data is available',
            style: TextStyle(
              fontSize: 14.sp,
              color: colors.textSecondary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required dynamic colors,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isDarkMode
              ? colors.primary.withOpacity(0.15)
              : colors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: colors.primary.withOpacity(0.2), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18.w,
              color: colors.primary,
            ),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                color: colors.primary,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIXED: Revenue calculation and material icon support
  List<Map<String, dynamic>> _getStatsDataWithCorrectCounts(
      AppLocalizations l10n,
      DashboardEntity dashboardData,
      AdminDataState adminState,
      ) {
    final locale = Localizations.localeOf(context).languageCode;

    // FIXED: Calculate revenue from orders if dashboard data is 0
    double actualRevenue = dashboardData.revenue;
    if (actualRevenue == 0.0) {
      actualRevenue = _calculateTotalRevenue(adminState.recentOrders);
    }

    // FIXED: Use proper order count
    int actualOrderCount = dashboardData.orderCount;
    if (actualOrderCount == 0) {
      actualOrderCount = adminState.recentOrders.length;
    }

    final actualUserCount = dashboardData.userCount > 0
        ? dashboardData.userCount
        : adminState.users.length;

    final actualProductCount = dashboardData.productCount > 0
        ? dashboardData.productCount
        : adminState.products.length;

    final actualCategoryCount = dashboardData.categoryCount > 0
        ? dashboardData.categoryCount
        : adminState.categories.length;

    final actualBannerCount = dashboardData.bannerCount > 0
        ? dashboardData.bannerCount
        : adminState.banners.length;

    final actualShortsCount = dashboardData.shortsCount > 0
        ? dashboardData.shortsCount
        : adminState.shorts.length;

    final actualReviewCount = dashboardData.reviewCount > 0
        ? dashboardData.reviewCount
        : adminState.reviews.length;

    final actualTopRatedCount = dashboardData.topRatedProductCount > 0
        ? dashboardData.topRatedProductCount
        : adminState.products.where((p) => p.isTopRated).length;

    final actualFeaturedCount = dashboardData.featuredProductCount > 0
        ? dashboardData.featuredProductCount
        : adminState.products.where((p) => p.isFeatured).length;

    final actualLowStockCount = dashboardData.lowStockProductCount > 0
        ? dashboardData.lowStockProductCount
        : adminState.products.where((p) => (p.stockQuantity ?? 0) <= 5).length;

    final actualNewArrivalCount = dashboardData.newArrivalCount > 0
        ? dashboardData.newArrivalCount
        : adminState.products.where((p) => p.isNewArrival).length;

    return [
      {
        'title': l10n.totalUsers ?? 'Total Users',
        'value': NumberFormatUtils.formatNumber(actualUserCount, locale),
        'svgIcon': Assets.icons.svg.icUsers,
        'materialIcon': null,
        'color': Colors.blue,
        'onTap': () => context.go('/admin/users'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.totalProducts ?? 'Total Products',
        'value': NumberFormatUtils.formatNumber(actualProductCount, locale),
        'svgIcon': Assets.icons.svg.icProduct,
        'materialIcon': null,
        'color': Colors.orange,
        'onTap': () => context.go('/admin/products'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.totalOrders ?? 'Total Orders',
        'value': NumberFormatUtils.formatNumber(actualOrderCount, locale),
        'svgIcon': Assets.icons.svg.icShoppingBag,
        'materialIcon': null,
        'color': Colors.green,
        'onTap': () => context.go('/admin/orders'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.totalRevenue ?? 'Total Revenue',
        'value': NumberFormatUtils.formatCurrency(actualRevenue, locale),
        'svgIcon': null,
        'materialIcon': Icons.attach_money_rounded, // CHANGED: Using Material icon
        'color': Colors.purple,
        'onTap': () => context.go('/admin/reports'),
        'isMaterialIcon': true, // NEW: Flag for Material icon
      },
      {
        'title': l10n.totalCategories ?? 'Total Categories',
        'value': NumberFormatUtils.formatNumber(actualCategoryCount, locale),
        'svgIcon': Assets.icons.svg.icCategory,
        'materialIcon': null,
        'color': Colors.teal,
        'onTap': () => context.go('/admin/categories'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.totalBanners ?? 'Total Banners',
        'value': NumberFormatUtils.formatNumber(actualBannerCount, locale),
        'svgIcon': Assets.icons.svg.icCarousel,
        'materialIcon': null,
        'color': Colors.pink,
        'onTap': () => context.go('/admin/banners'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.totalShorts ?? 'Total Shorts',
        'value': NumberFormatUtils.formatNumber(actualShortsCount, locale),
        'svgIcon': Assets.icons.svg.icShorts,
        'materialIcon': null,
        'color': Colors.deepOrange,
        'onTap': () => context.go('/admin/shorts'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.totalReviews ?? 'Total Reviews',
        'value': NumberFormatUtils.formatNumber(actualReviewCount, locale),
        'svgIcon': Assets.icons.svg.icReview,
        'materialIcon': null,
        'color': Colors.amber,
        'onTap': () => context.go('/admin/reviews'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.topRatedProducts ?? 'Top Rated Products',
        'value': NumberFormatUtils.formatNumber(actualTopRatedCount, locale),
        'svgIcon': Assets.icons.svg.icStar,
        'materialIcon': null,
        'color': Colors.indigo,
        'onTap': () => context.go('/admin/products?filter=top-rated'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.featuredProducts ?? 'Featured Products',
        'value': NumberFormatUtils.formatNumber(actualFeaturedCount, locale),
        'svgIcon': Assets.icons.svg.icFeatured,
        'materialIcon': null,
        'color': Colors.cyan,
        'onTap': () => context.go('/admin/products?filter=featured'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.lowStockProducts ?? 'Low Stock Products',
        'value': NumberFormatUtils.formatNumber(actualLowStockCount, locale),
        'svgIcon': Assets.icons.svg.icWarning,
        'materialIcon': null,
        'color': Colors.red,
        'onTap': () => context.go('/admin/products?filter=low-stock'),
        'isMaterialIcon': false,
      },
      {
        'title': l10n.newArrivals ?? 'New Arrivals',
        'value': NumberFormatUtils.formatNumber(actualNewArrivalCount, locale),
        'svgIcon': Assets.icons.svg.icNewArrival,
        'materialIcon': null,
        'color': Colors.lightGreen,
        'onTap': () => context.go('/admin/products?filter=new-arrival'),
        'isMaterialIcon': false,
      },
    ];
  }

  // ADD: Revenue calculation method
  double _calculateTotalRevenue(List<dynamic> orders) {
    double total = 0.0;
    for (var order in orders) {
      final status = order.orderStatus.toLowerCase();
      if (status == 'delivered' || status == 'completed') {
        total += order.totalAmount;
      }
    }
    return total;
  }
}