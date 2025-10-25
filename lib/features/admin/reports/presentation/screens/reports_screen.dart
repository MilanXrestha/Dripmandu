import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../bloc/report_bloc.dart';
import '../widgets/order_status_chart.dart';
import '../widgets/payment_method_chart.dart';
import '../widgets/report_shimmer.dart';
import '../widgets/revenue_trend_chart.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late TabController _tabController;

  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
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

    _tabController = TabController(length: 3, vsync: this);
    _animationController.forward();

    // Load initial data
    context.read<ReportBloc>().add(const LoadReportsEvent(period: 'week'));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: Transform.translate(
                offset: Offset(0, _slideAnimation.value),
                child: BlocConsumer<ReportBloc, ReportState>(
                  listener: (context, state) {
                    if (state is ReportError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message),
                          backgroundColor: colors.error,
                          behavior: SnackBarBehavior.floating,
                          margin: EdgeInsets.all(16.r),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(24.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeaderSection(context, l10n, state),
                                SizedBox(height: 24.h),
                                _buildPeriodSelector(context, state),
                                SizedBox(height: 32.h),
                                _buildContent(context, state, l10n),
                                SizedBox(height: 40.h),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderSection(
      BuildContext context,
      AppLocalizations l10n,
      ReportState state,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: colors.textPrimary.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : colors.textSecondary.withAlpha(25),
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
                  l10n.reports,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  _getSubtitle(state),
                  style: AppTextStyles.bodyLarge.copyWith(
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
                  color: colors.primary.withAlpha(76),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.analytics_rounded,
                  color: colors.surface,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Analytics',
                  style: AppTextStyles.buttonLarge.copyWith(
                    color: colors.surface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(BuildContext context, ReportState state) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final currentPeriod = state is ReportLoaded ? state.currentPeriod : 'week';

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: colors.textPrimary.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : colors.textSecondary.withAlpha(25),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: colors.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.date_range_rounded,
                  size: 20.sp,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                l10n.reportPeriod,
                style: AppTextStyles.h4.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          if (state is ReportLoaded &&
              state.currentPeriod == 'custom' &&
              state.startDate != null &&
              state.endDate != null) ...[
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: colors.primary.withAlpha(25),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: colors.primary.withAlpha(76),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    color: colors.primary,
                    size: 16.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    '${state.startDate} to ${state.endDate}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
          ],
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: [
              _buildPeriodButton(context, 'week', l10n.thisWeek, currentPeriod),
              _buildPeriodButton(context, 'month', l10n.thisMonth, currentPeriod),
              _buildPeriodButton(context, 'quarter', l10n.thisQuarter, currentPeriod),
              _buildPeriodButton(context, 'year', l10n.thisYear, currentPeriod),
              _buildCustomDateButton(context, currentPeriod),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(
      BuildContext context,
      String period,
      String label,
      String currentPeriod,
      ) {
    final colors = context.colors;
    final isSelected = currentPeriod == period;

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? colors.primary : colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isSelected
              ? colors.primary
              : colors.textSecondary.withAlpha(51),
          width: 1.5,
        ),
        boxShadow: isSelected ? [
          BoxShadow(
            color: colors.primary.withAlpha(76),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ] : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            context.read<ReportBloc>().add(ChangeReportPeriodEvent(period: period));
          },
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isSelected ? colors.surface : colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomDateButton(BuildContext context, String currentPeriod) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isSelected = currentPeriod == 'custom';

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? colors.primary : colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isSelected
              ? colors.primary
              : colors.textSecondary.withAlpha(51),
          width: 1.5,
        ),
        boxShadow: isSelected ? [
          BoxShadow(
            color: colors.primary.withAlpha(76),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ] : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            final initialDateRange = DateTimeRange(
              start: DateTime.now().subtract(const Duration(days: 30)),
              end: DateTime.now(),
            );

            final dateRange = await showDateRangePicker(
              context: context,
              initialDateRange: _selectedDateRange ?? initialDateRange,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: Theme.of(context).colorScheme.copyWith(
                      primary: colors.primary,
                    ),
                  ),
                  child: child!,
                );
              },
            );

            if (dateRange != null) {
              setState(() => _selectedDateRange = dateRange);

              context.read<ReportBloc>().add(ChangeCustomDateRangeEvent(
                startDate: _dateFormat.format(dateRange.start),
                endDate: _dateFormat.format(dateRange.end),
              ));
            }
          },
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  color: isSelected ? colors.surface : colors.textPrimary,
                  size: 16.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  l10n.customDate,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isSelected ? colors.surface : colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context,
      ReportState state,
      AppLocalizations l10n,
      ) {
    if (state is ReportLoading) {
      return const ReportShimmer();
    }

    if (state is ReportLoaded) {
      return _buildReportContent(context, state, l10n);
    }

    if (state is ReportError) {
      return _buildErrorContent(context, state, l10n);
    }

    return _buildEmptyContent(context, l10n);
  }

  Widget _buildReportContent(
      BuildContext context,
      ReportLoaded state,
      AppLocalizations l10n,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Tab Bar
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              if (!isDarkMode)
                BoxShadow(
                  color: colors.textPrimary.withAlpha(20),
                  blurRadius: 15,
                  spreadRadius: 0,
                  offset: const Offset(0, 5),
                ),
            ],
            border: Border.all(
              color: isDarkMode
                  ? colors.primary.withAlpha(38)
                  : colors.textSecondary.withAlpha(25),
              width: 1,
            ),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: colors.primary,
            unselectedLabelColor: colors.textSecondary,
            indicatorColor: colors.primary,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.tab,
            labelStyle: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w500,
            ),
            tabs: [
              Tab(text: 'Payments'),
              Tab(text: 'Orders'),
              Tab(text: 'Revenue'),
            ],
          ),
        ),
        SizedBox(height: 24.h),

        // Tab Content
        SizedBox(
          height: 600.h,
          child: TabBarView(
            controller: _tabController,
            children: [
              PaymentMethodChart(paymentMethodAnalytics: state.report.paymentMethodAnalytics),
              OrderStatusChart(orderStatusAnalytics: state.report.orderStatusAnalytics),
              RevenueTrendChart(
                monthlyRevenue: state.report.monthlyRevenue,
                dailyRevenue: state.report.dailyRevenue,
                period: state.currentPeriod,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorContent(
      BuildContext context,
      ReportError state,
      AppLocalizations l10n,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: colors.textPrimary.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.error.withAlpha(76)
                : colors.error.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 80.sp,
              color: colors.error,
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.failedToLoadReports,
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              state.message,
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () {
                context.read<ReportBloc>().add(const LoadReportsEvent(period: 'week'));
              },
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: Text(l10n.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.surface,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyContent(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: colors.textPrimary.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : colors.textSecondary.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 80.sp,
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              'No Reports Available',
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'Reports will appear here once data is available',
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _getSubtitle(ReportState state) {
    if (state is ReportLoading) {
      return 'Loading analytics data...';
    } else if (state is ReportLoaded) {
      return 'Analytics for ${_formatPeriod(state.currentPeriod)}';
    } else if (state is ReportError) {
      return 'Error loading reports';
    } else {
      return 'Business analytics and insights';
    }
  }

  String _formatPeriod(String period) {
    switch (period) {
      case 'week':
        return 'this week';
      case 'month':
        return 'this month';
      case 'quarter':
        return 'this quarter';
      case 'year':
        return 'this year';
      case 'custom':
        return 'custom period';
      default:
        return period;
    }
  }
}