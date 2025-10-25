import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/order_entity.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../bloc/order_bloc.dart';
import '../widgets/order_list_item.dart';

class OrderListScreen extends StatefulWidget {
  final String? status;
  const OrderListScreen({Key? key, this.status}) : super(key: key);

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  final List<String> _tabs = [
    'all',
    'pending',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
    'returned',
    'refunded',
  ];
  String _currentFilter = 'all';

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: _tabs.length, vsync: this);

    if (widget.status != null && _tabs.contains(widget.status)) {
      _currentFilter = widget.status!;
      _tabController.index = _tabs.indexOf(widget.status!);
    }

    _tabController.addListener(_handleTabChange);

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

    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
    });
  }

  @override
  void didUpdateWidget(OrderListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status != oldWidget.status) {
      if (widget.status != null && _tabs.contains(widget.status)) {
        _currentFilter = widget.status!;
        _tabController.index = _tabs.indexOf(widget.status!);
      } else {
        _currentFilter = 'all';
        _tabController.index = 0;
      }
      _loadFilteredOrders();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _currentFilter = _tabs[_tabController.index];
      });
      _loadFilteredOrders();
    }
  }

  void _loadOrders() {
    final adminDataState = context.read<AdminDataBloc>().state;

    
    

    if (adminDataState.recentOrders.isNotEmpty) {
      
      context.read<OrderBloc>().add(
        SetOrdersEvent(adminDataState.recentOrders, filter: _currentFilter),
      );
    } else {
      
      context.read<OrderBloc>().add(LoadOrdersEvent(status: null));
    }
  }

  void _loadFilteredOrders() {
    final adminDataState = context.read<AdminDataBloc>().state;

    

    if (adminDataState.recentOrders.isNotEmpty) {
      
      context.read<OrderBloc>().add(
        SetOrdersEvent(adminDataState.recentOrders, filter: _currentFilter),
      );
    } else {
      
      context.read<OrderBloc>().add(LoadOrdersEvent(status: null));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Column(
        children: [
          _buildTabBar(context),
          Expanded(
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: Transform.translate(
                    offset: Offset(0, _slideAnimation.value),
                    child: BlocListener<AdminDataBloc, AdminDataState>(
                      listenWhen: (previous, current) =>
                      previous.recentOrders != current.recentOrders,
                      listener: (context, adminState) {
                        if (adminState.recentOrders.isNotEmpty) {
                          
                          context.read<OrderBloc>().add(
                            SetOrdersEvent(adminState.recentOrders,
                                filter: _currentFilter),
                          );
                        }
                      },
                      child: BlocConsumer<OrderBloc, OrderState>(
                        listener: (context, state) {
                          // FIXED: Bottom positioned snackbars
                          if (state is OrderUpdatingStatus) {
                            _showInfoSnackbar(
                              context,
                              'Updating order status...',
                              Icons.sync_rounded,
                              colors,
                            );
                          } else if (state is OrderSendingNotification) {
                            _showInfoSnackbar(
                              context,
                              'Sending notification to customer...',
                              Icons.notifications_active_rounded,
                              colors,
                            );
                          } else if (state is OrderOperationSuccess) {
                            _showSuccessSnackbar(
                              context,
                              state.message,
                              colors,
                            );

                            if (state.operation == OrderOperation.update) {
                              context
                                  .read<AdminDataBloc>()
                                  .add(RefreshOrdersDataEvent());
                            }
                          } else if (state is OrderError) {
                            _showErrorSnackbar(
                              context,
                              state.message,
                              colors,
                            );
                          }
                        },
                        builder: (context, state) {
                          return RefreshIndicator(
                            onRefresh: () async {
                              context
                                  .read<AdminDataBloc>()
                                  .add(RefreshOrdersDataEvent());
                              await Future.delayed(
                                  const Duration(milliseconds: 1500));
                            },
                            color: colors.primary,
                            child: SingleChildScrollView(
                              padding: EdgeInsets.all(24.w),
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildHeaderSection(context, l10n, state),
                                  SizedBox(height: 32.h),
                                  _buildContent(context, state, l10n),
                                  SizedBox(height: 40.h),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // FIXED: Normal bottom positioned snackbar
  void _showInfoSnackbar(
      BuildContext context,
      String message,
      IconData icon,
      dynamic colors,
      ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20.w,
              height: 20.w,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: colors.primary,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w), // Normal position
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // FIXED: Normal bottom positioned snackbar
  void _showSuccessSnackbar(
      BuildContext context,
      String message,
      dynamic colors,
      ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: colors.success,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w), // Normal position
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // FIXED: Normal bottom positioned snackbar
  void _showErrorSnackbar(
      BuildContext context,
      String message,
      dynamic colors,
      ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: colors.error,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w), // Normal position
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDarkMode
                ? Colors.white.withAlpha(25)
                : Colors.grey.withAlpha(38),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: colors.primary,
        unselectedLabelColor: colors.textSecondary,
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: AppTextStyles.bodyMedium.copyWith(
          fontWeight: FontWeight.w500,
        ),
        indicatorColor: colors.primary,
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'All Orders'),
          Tab(text: 'Pending'),
          Tab(text: 'Processing'),
          Tab(text: 'Shipped'),
          Tab(text: 'Delivered'),
          Tab(text: 'Cancelled'),
          Tab(text: 'Returned'),
          Tab(text: 'Refunded'),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(
      BuildContext context,
      AppLocalizations l10n,
      OrderState state,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    int totalCount = 0;

    if (state is OrdersLoaded) {
      totalCount = state.orders.length;
    } else if (state is OrderUpdatingStatus) {
      totalCount = state.currentOrders.length;
    } else if (state is OrderSendingNotification) {
      totalCount = state.currentOrders.length;
    } else if (state is OrderOperationSuccess) {
      totalCount = state.currentOrders.length;
    }

    return Container(
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : Colors.grey.withAlpha(25),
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
                  _currentFilter == 'all'
                      ? l10n.orders
                      : '${_capitalizeFirstLetter(_currentFilter)} ${l10n.orders}',
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '$totalCount ${l10n.orders.toLowerCase()}',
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
                  Icons.shopping_bag_rounded,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  '$totalCount',
                  style: AppTextStyles.buttonLarge.copyWith(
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

  Widget _buildContent(
      BuildContext context,
      OrderState state,
      AppLocalizations l10n,
      ) {
    if (state is OrderLoading) {
      return _buildShimmerLoading();
    }

    List<OrderEntity> ordersToShow = [];

    if (state is OrdersLoaded) {
      ordersToShow = state.orders;
    } else if (state is OrderUpdatingStatus) {
      ordersToShow = state.currentOrders;
    } else if (state is OrderSendingNotification) {
      ordersToShow = state.currentOrders;
    } else if (state is OrderOperationSuccess) {
      ordersToShow = state.currentOrders;
    }

    if (ordersToShow.isNotEmpty) {
      
      return _buildOrdersList(context, ordersToShow);
    }

    if (state is OrderError) {
      return _buildErrorContent(context, state, l10n);
    }

    return _buildEmptyContent(context, l10n);
  }

  Widget _buildOrdersList(BuildContext context, List<OrderEntity> orders) {
    if (orders.isEmpty) {
      return _buildEmptyContent(context, AppLocalizations.of(context)!);
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: orders.length,
      separatorBuilder: (context, index) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        final order = orders[index];
        return OrderListItem(
          order: order,
          onTap: () {
            context.go('/admin/orders/${order.id}');
          },
          onStatusUpdate: (status) {
            context.read<OrderBloc>().add(
              UpdateOrderStatusEvent(
                id: order.id,
                status: status,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyContent(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: isDarkMode ? colors.surface : colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : Colors.grey.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 80.sp,
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              _currentFilter == 'all'
                  ? l10n.noOrders
                  : 'No ${_currentFilter} orders found',
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'No orders to display',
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

  Widget _buildErrorContent(
      BuildContext context,
      OrderError state,
      AppLocalizations l10n,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: isDarkMode ? colors.surface : colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : Colors.grey.withAlpha(25),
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
              'Failed to load orders',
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
                context.read<AdminDataBloc>().add(RefreshOrdersDataEvent());
              },
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: Text(l10n.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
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

  Widget _buildShimmerLoading() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDarkMode ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDarkMode ? Colors.grey[700]! : Colors.grey[100]!;
    final colors = context.colors;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        separatorBuilder: (context, index) => SizedBox(height: 16.h),
        itemBuilder: (context, index) => Container(
          height: 220.h, // Increased for product preview
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isDarkMode
                  ? colors.primary.withAlpha(38)
                  : Colors.grey.withAlpha(25),
              width: 1,
            ),
          ),
        ),
      ),
    );
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}