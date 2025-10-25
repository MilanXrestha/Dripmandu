import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/transaction_entity.dart';
import '../bloc/transaction_bloc.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({Key? key}) : super(key: key);

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  final ScrollController _scrollController = ScrollController();

  int _currentPage = 1;
  final int _pageSize = 20;
  String _selectedFilter = 'all';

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

    _animationController.forward();

    _loadTransactions();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final state = context.read<TransactionBloc>().state;
      if (state is TransactionsLoaded && !state.hasReachedMax) {
        _loadMoreTransactions();
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _loadTransactions() {
    _currentPage = 1;
    context.read<TransactionBloc>().add(
      LoadTransactionsEvent(page: _currentPage, limit: _pageSize),
    );
  }

  void _loadMoreTransactions() {
    _currentPage++;
    context.read<TransactionBloc>().add(
      LoadMoreTransactionsEvent(page: _currentPage, limit: _pageSize),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.surface,
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: Transform.translate(
              offset: Offset(0, _slideAnimation.value),
              child: BlocConsumer<TransactionBloc, TransactionState>(
                listener: (context, state) {
                  if (state is TransactionError) {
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
                  return RefreshIndicator(
                    onRefresh: () async {
                      _loadTransactions();
                      await Future.delayed(const Duration(milliseconds: 1500));
                    },
                    color: colors.primary,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: EdgeInsets.all(24.w),
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderSection(context, l10n, state),
                          SizedBox(height: 24.h),
                          _buildFilterSection(context, l10n),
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
          );
        },
      ),
    );
  }

  Widget _buildHeaderSection(
      BuildContext context,
      AppLocalizations l10n,
      TransactionState state,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    int totalCount = 0;
    double totalAmount = 0;

    if (state is TransactionsLoaded) {
      totalCount = state.total;
      totalAmount = state.transactions.fold(0, (sum, t) => sum + t.amount);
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.transactions,
                      style: AppTextStyles.h2.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Transaction history and records',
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
                      Icons.receipt_long_rounded,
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
          if (state is TransactionsLoaded && state.transactions.isNotEmpty) ...[
            SizedBox(height: 24.h),
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF10B981).withAlpha(25),
                    const Color(0xFF10B981).withAlpha(12),
                  ],
                ),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: const Color(0xFF10B981).withAlpha(76),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Revenue',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Rs. ${totalAmount.toStringAsFixed(2)}',
                        style: AppTextStyles.h4.copyWith(
                          color: const Color(0xFF10B981),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final filters = [
      {'id': 'all', 'label': 'All', 'icon': Icons.all_inclusive_rounded},
      {'id': 'completed', 'label': 'Completed', 'icon': Icons.check_circle_rounded},
      {'id': 'pending', 'label': 'Pending', 'icon': Icons.pending_rounded},
      {'id': 'failed', 'label': 'Failed', 'icon': Icons.cancel_rounded},
      {'id': 'refunded', 'label': 'Refunded', 'icon': Icons.replay_rounded},
    ];

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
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
      child: Wrap(
        spacing: 12.w,
        runSpacing: 12.h,
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter['id'];
          return InkWell(
            onTap: () {
              setState(() {
                _selectedFilter = filter['id'] as String;
              });
              // TODO: Filter transactions based on status
            },
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.primary
                    : colors.primary.withAlpha(25),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: isSelected
                      ? colors.primary
                      : colors.primary.withAlpha(76),
                  width: isSelected ? 0 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    filter['icon'] as IconData,
                    size: 18.sp,
                    color: isSelected ? Colors.white : colors.primary,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    filter['label'] as String,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isSelected ? Colors.white : colors.primary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context,
      TransactionState state,
      AppLocalizations l10n,
      ) {
    if ((state is TransactionInitial) ||
        (state is TransactionLoading && _currentPage == 1)) {
      return _buildShimmerLoading();
    }

    if (state is TransactionsLoaded) {
      if (state.transactions.isEmpty) {
        return _buildEmptyContent(context, l10n);
      }
      return _buildTransactionsList(context, state);
    }

    if (state is TransactionError && _currentPage == 1) {
      return _buildErrorContent(context, state, l10n);
    }

    return const SizedBox.shrink();
  }

  Widget _buildTransactionsList(
      BuildContext context,
      TransactionsLoaded state,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.transactions.length,
          separatorBuilder: (context, index) => SizedBox(height: 16.h),
          itemBuilder: (context, index) {
            final transaction = state.transactions[index];
            return _buildTransactionCard(context, transaction);
          },
        ),
        if (!state.hasReachedMax)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: SizedBox(
              width: 30.w,
              height: 30.h,
              child: CircularProgressIndicator(
                color: colors.primary,
                strokeWidth: 3.w,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTransactionCard(
      BuildContext context,
      TransactionEntity transaction,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM dd, yyyy · HH:mm');
    final currencyFormat = NumberFormat.currency(symbol: 'Rs. ');

    DateTime? createdAt;
    try {
      createdAt = DateTime.parse(transaction.createdAt);
    } catch (_) {
      createdAt = DateTime.now();
    }

    final formattedDate = dateFormat.format(createdAt);

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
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
      child: InkWell(
        onTap: () => context.go('/admin/transactions/${transaction.id}'),
        borderRadius: BorderRadius.circular(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: _getStatusColor(transaction.status)
                                  .withAlpha(25),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Icon(
                              _getStatusIcon(transaction.status),
                              size: 20.sp,
                              color: _getStatusColor(transaction.status),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Transaction #${transaction.id.substring(0, transaction.id.length > 12 ? 12 : transaction.id.length)}',
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  formattedDate,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      currencyFormat.format(transaction.amount),
                      style: AppTextStyles.h5.copyWith(
                        color: const Color(0xFF10B981),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    _buildStatusBadge(context, transaction.status),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Container(
              height: 1,
              color: isDarkMode
                  ? Colors.white.withAlpha(25)
                  : Colors.black.withAlpha(25),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildInfoChip(
                    context,
                    Icons.receipt_rounded,
                    'Order',
                    '#${transaction.orderId.substring(0, transaction.orderId.length > 8 ? 8 : transaction.orderId.length)}',
                        () => context.go('/admin/orders/${transaction.orderId}'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildInfoChip(
                    context,
                    Icons.payment_rounded,
                    'Method',
                    _formatPaymentMethod(transaction.paymentMethod),
                    null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(
      BuildContext context,
      IconData icon,
      String label,
      String value,
      VoidCallback? onTap,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isDarkMode
              ? Colors.white.withAlpha(12)
              : Colors.grey.withAlpha(25),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isDarkMode
                ? Colors.white.withAlpha(25)
                : Colors.grey.withAlpha(76),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16.sp, color: colors.textSecondary),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                      fontSize: 10.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    value,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: onTap != null ? colors.primary : colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      decoration: onTap != null
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final statusColor = _getStatusColor(status);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(25),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(
          color: statusColor.withAlpha(76),
        ),
      ),
      child: Text(
        _formatStatus(status),
        style: AppTextStyles.bodySmall.copyWith(
          color: statusColor,
          fontWeight: FontWeight.w700,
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
              Icons.receipt_long_rounded,
              size: 80.sp,
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.noTransactions,
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'No transactions to display',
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
      TransactionError state,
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
              l10n.failedToLoadTransactions,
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
              onPressed: _loadTransactions,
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
          height: 140.h,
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

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'success':
      case 'paid':
        return Icons.check_circle_rounded;
      case 'pending':
        return Icons.pending_rounded;
      case 'failed':
      case 'canceled':
      case 'cancelled':
        return Icons.cancel_rounded;
      case 'refunded':
        return Icons.replay_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'success':
      case 'paid':
        return const Color(0xFF10B981);
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'failed':
      case 'canceled':
      case 'cancelled':
        return const Color(0xFFEF4444);
      case 'refunded':
        return const Color(0xFF3B82F6);
      default:
        return Colors.grey;
    }
  }

  String _formatStatus(String status) {
    final l10n = AppLocalizations.of(context)!;
    switch (status.toLowerCase()) {
      case 'completed':
      case 'success':
      case 'paid':
        return l10n.completed;
      case 'pending':
        return l10n.pending;
      case 'failed':
        return l10n.failed;
      case 'canceled':
      case 'cancelled':
        return l10n.cancelled;
      case 'refunded':
        return l10n.refunded;
      default:
        return status;
    }
  }

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'card':
        return 'Card';
      case 'paypal':
        return 'PayPal';
      case 'khalti':
        return 'Khalti';
      case 'esewa':
        return 'eSewa';
      case 'cod':
        return 'COD';
      default:
        return method;
    }
  }
}