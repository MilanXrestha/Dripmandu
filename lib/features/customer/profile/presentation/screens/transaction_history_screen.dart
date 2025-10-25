import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_colors.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/transactions/domain/entities/transaction_entity.dart';
import '../bloc/transaction/customer_transaction_bloc.dart';
import '../bloc/transaction/customer_transaction_event.dart';
import '../bloc/transaction/customer_transaction_state.dart';
import '../../presentation/cubit/user_profile_cubit.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CustomerTransactionBloc>().add(
      const LoadUserTransactionsEvent(forceRefresh: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l10n.transactionHistory,
          style: AppTextStyles.h4.copyWith(
            color: colors.textPrimary,
          ),
        ),
        actions: [
          BlocBuilder<CustomerTransactionBloc, CustomerTransactionState>(
            builder: (context, state) {
              if (state.status == CustomerTransactionStatus.loaded &&
                  state.transactions.isNotEmpty) {
                return PopupMenuButton<String>(
                  icon: Icon(
                    Icons.filter_list,
                    color: colors.textPrimary,
                  ),
                  onSelected: (value) {
                    context.read<CustomerTransactionBloc>().add(
                      FilterTransactionsByStatusEvent(value),
                    );
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'all',
                      child: Row(
                        children: [
                          Icon(
                            Icons.clear_all,
                            size: 18.sp,
                            color: state.selectedFilter == 'all'
                                ? colors.primary
                                : colors.textSecondary,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            l10n.allTransactions,
                            style: TextStyle(
                              color: state.selectedFilter == 'all'
                                  ? colors.primary
                                  : colors.textPrimary,
                              fontWeight: state.selectedFilter == 'all'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'completed',
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 18.sp,
                            color: state.selectedFilter == 'completed'
                                ? colors.success
                                : colors.textSecondary,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            l10n.completed,
                            style: TextStyle(
                              color: state.selectedFilter == 'completed'
                                  ? colors.success
                                  : colors.textPrimary,
                              fontWeight: state.selectedFilter == 'completed'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'pending',
                      child: Row(
                        children: [
                          Icon(
                            Icons.pending_outlined,
                            size: 18.sp,
                            color: state.selectedFilter == 'pending'
                                ? Colors.orange
                                : colors.textSecondary,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            l10n.pending,
                            style: TextStyle(
                              color: state.selectedFilter == 'pending'
                                  ? Colors.orange
                                  : colors.textPrimary,
                              fontWeight: state.selectedFilter == 'pending'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'failed',
                      child: Row(
                        children: [
                          Icon(
                            Icons.cancel_outlined,
                            size: 18.sp,
                            color: state.selectedFilter == 'failed'
                                ? colors.error
                                : colors.textSecondary,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            l10n.failed,
                            style: TextStyle(
                              color: state.selectedFilter == 'failed'
                                  ? colors.error
                                  : colors.textPrimary,
                              fontWeight: state.selectedFilter == 'failed'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<UserProfileCubit, UserProfileState>(
        builder: (context, profileState) {
          if (profileState.status != UserProfileStatus.loaded ||
              profileState.user == null) {
            return _buildNotLoggedInView(l10n, colors);
          }

          return BlocBuilder<CustomerTransactionBloc, CustomerTransactionState>(
            builder: (context, state) {

              if (state.status == CustomerTransactionStatus.loading) {
                return _buildShimmerLoading(colors);
              }

              if (state.status == CustomerTransactionStatus.error) {
                return _buildErrorView(state.errorMessage, colors, l10n);
              }

              if (state.transactions.isEmpty) {
                return _buildEmptyView(l10n, colors);
              }

              if (state.displayTransactions.isEmpty && state.selectedFilter != 'all') {
                return _buildNoFilteredTransactionsView(
                  state.selectedFilter,
                  colors,
                  l10n,
                  locale,
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<CustomerTransactionBloc>().add(
                    const RefreshUserTransactionsEvent(),
                  );
                  await Future.delayed(const Duration(seconds: 1));
                },
                color: colors.primary,
                child: ListView.separated(
                  padding: EdgeInsets.all(16.w),
                  itemCount: state.displayTransactions.length + 1,
                  separatorBuilder: (context, index) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildSummaryCard(state, colors, l10n, locale);
                    }

                    final transaction = state.displayTransactions[index - 1];
                    return _buildTransactionCard(
                      transaction,
                      colors,
                      l10n,
                      locale,
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildShimmerLoading(AppColors colors) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          // Summary Card Shimmer
          Shimmer.fromColors(
            baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
            highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
            child: Container(
              width: double.infinity,
              height: 180.h,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
          ),
          SizedBox(height: 12.h),

          // Transaction Cards Shimmer (5 cards)
          ...List.generate(
            5,
                (index) => Column(
              children: [
                Shimmer.fromColors(
                  baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                  highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
                  child: Container(
                    width: double.infinity,
                    height: 140.h,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                ),
                if (index < 4) SizedBox(height: 12.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
      CustomerTransactionState state,
      AppColors colors,
      AppLocalizations l10n,
      String locale,
      ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isNepali = locale.contains('ne');

    final displayedTransactions = state.displayTransactions;

    final totalAmount = displayedTransactions.fold<double>(
      0,
          (sum, t) => sum + (t.status.toLowerCase() == 'completed' ? t.amount : 0),
    );

    final completedCount = displayedTransactions
        .where((t) => t.status.toLowerCase() == 'completed')
        .length;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: colors.textSecondary.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.08),
            blurRadius: 8.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: colors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  size: 24.sp,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.selectedFilter == 'all'
                          ? l10n.totalSpent
                          : '${_getFilterLabel(state.selectedFilter, l10n)} ${l10n.totalSpent}',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (state.selectedFilter != 'all')
                      Text(
                        '${displayedTransactions.length} of ${state.transactions.length} transactions',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Total Amount
          Text(
            NumberFormatUtils.formatCurrency(totalAmount, locale),
            style: AppTextStyles.h3.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16.h),

          // Divider
          Divider(
            color: colors.textSecondary.withOpacity(0.2),
            height: 1,
          ),
          SizedBox(height: 16.h),

          // Stats
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  l10n.total,
                  isNepali
                      ? NumberFormatUtils.formatNumber(
                    displayedTransactions.length,
                    locale,
                  )
                      : displayedTransactions.length.toString(),
                  Icons.receipt_long,
                  colors,
                ),
              ),
              Container(
                width: 1,
                height: 40.h,
                color: colors.textSecondary.withOpacity(0.2),
              ),
              Expanded(
                child: _buildStatItem(
                  l10n.completed,
                  isNepali
                      ? NumberFormatUtils.formatNumber(completedCount, locale)
                      : completedCount.toString(),
                  Icons.check_circle,
                  colors,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getFilterLabel(String filter, AppLocalizations l10n) {
    switch (filter.toLowerCase()) {
      case 'completed':
        return l10n.completed;
      case 'pending':
        return l10n.pending;
      case 'failed':
        return l10n.failed;
      default:
        return filter;
    }
  }

  Widget _buildStatItem(
      String label,
      String value,
      IconData icon,
      AppColors colors,
      ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: colors.primary, size: 16.sp),
            SizedBox(width: 4.w),
            Text(
              value,
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(
      TransactionEntity transaction,
      AppColors colors,
      AppLocalizations l10n,
      String locale,
      ) {
    final isNepali = locale.contains('ne');

    return InkWell(
      onTap: () {
        if (transaction.orderId.isNotEmpty) {
          context.push('/profile/orders/${transaction.orderId}');
        }
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: colors.textSecondary.withOpacity(0.1),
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
                        '${l10n.transactionId}: ${isNepali ? NumberFormatUtils.convertToDevanagari(transaction.transactionId) : transaction.transactionId}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        _formatDate(transaction.createdAt, locale),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                _buildStatusBadge(transaction.status, colors, l10n),
              ],
            ),
            SizedBox(height: 12.h),
            Divider(
              color: colors.textSecondary.withOpacity(0.1),
              height: 1,
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.amount,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      NumberFormatUtils.formatCurrency(
                        transaction.amount,
                        locale,
                      ),
                      style: AppTextStyles.h5.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.paymentMethod,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          _getPaymentMethodIcon(transaction.paymentMethod),
                          size: 16.sp,
                          color: colors.textPrimary,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          _getPaymentMethodLabel(
                            transaction.paymentMethod,
                            l10n,
                          ),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            if (transaction.orderId.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Row(
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 14.sp,
                    color: colors.secondary,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    '${l10n.order} #${isNepali ? NumberFormatUtils.convertToDevanagari(transaction.orderId) : transaction.orderId}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.secondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 10.sp,
                    color: colors.secondary,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(
      String status,
      AppColors colors,
      AppLocalizations l10n,
      ) {
    Color backgroundColor;
    Color textColor;
    IconData icon;
    String label;

    switch (status.toLowerCase()) {
      case 'completed':
        backgroundColor = colors.success.withOpacity(0.1);
        textColor = colors.success;
        icon = Icons.check_circle;
        label = l10n.completed;
        break;
      case 'pending':
        backgroundColor = Colors.orange.withOpacity(0.1);
        textColor = Colors.orange;
        icon = Icons.pending;
        label = l10n.pending;
        break;
      case 'failed':
        backgroundColor = colors.error.withOpacity(0.1);
        textColor = colors.error;
        icon = Icons.cancel;
        label = l10n.failed;
        break;
      default:
        backgroundColor = colors.textSecondary.withOpacity(0.1);
        textColor = colors.textSecondary;
        icon = Icons.help_outline;
        label = status;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: 6.h,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: textColor),
          SizedBox(width: 4.w),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPaymentMethodIcon(String method) {
    switch (method.toLowerCase()) {
      case 'esewa':
        return Icons.account_balance_wallet;
      case 'cod':
      case 'cash_on_delivery':
        return Icons.money;
      case 'card':
      case 'credit_card':
        return Icons.credit_card;
      default:
        return Icons.payment;
    }
  }

  String _getPaymentMethodLabel(String method, AppLocalizations l10n) {
    switch (method.toLowerCase()) {
      case 'esewa':
        return 'eSewa';
      case 'cod':
      case 'cash_on_delivery':
        return l10n.cashOnDelivery;
      case 'card':
      case 'credit_card':
        return l10n.card;
      default:
        return method;
    }
  }

  String _formatDate(String dateString, String locale) {
    try {
      final date = DateTime.parse(dateString);
      final formatted = DateFormat('MMM dd, yyyy • hh:mm a').format(date);

      if (locale.contains('ne')) {
        return NumberFormatUtils.convertToDevanagari(formatted);
      }

      return formatted;
    } catch (e) {
      return dateString;
    }
  }

  Widget _buildEmptyView(AppLocalizations l10n, AppColors colors) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 80.sp,
                color: colors.primary,
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              l10n.noTransactions,
              style: AppTextStyles.h4.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.noTransactionsDescription,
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

  Widget _buildNoFilteredTransactionsView(
      String filter,
      AppColors colors,
      AppLocalizations l10n,
      String locale,
      ) {
    final filterLabel = _getFilterLabel(filter, l10n);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: colors.textSecondary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.filter_list_off,
                size: 80.sp,
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'No $filterLabel Transactions',
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'You don\'t have any $filterLabel transactions yet.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            TextButton.icon(
              onPressed: () {
                context.read<CustomerTransactionBloc>().add(
                  const FilterTransactionsByStatusEvent('all'),
                );
              },
              icon: const Icon(Icons.clear_all),
              label: Text(l10n.allTransactions),
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(
      String error,
      AppColors colors,
      AppLocalizations l10n,
      ) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80.sp,
              color: colors.error,
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.error,
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              error,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () {
                context.read<CustomerTransactionBloc>().add(
                  const LoadUserTransactionsEvent(forceRefresh: true),
                );
              },
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotLoggedInView(AppLocalizations l10n, AppColors colors) {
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
          ],
        ),
      ),
    );
  }
}