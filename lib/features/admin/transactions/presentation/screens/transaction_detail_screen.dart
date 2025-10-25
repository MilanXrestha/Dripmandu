import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/resources/app_colors.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/transaction_entity.dart';
import '../bloc/transaction_bloc.dart';

class TransactionDetailScreen extends StatefulWidget {
  final String id;

  const TransactionDetailScreen({Key? key, required this.id}) : super(key: key);

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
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

    // Load transaction data
    context.read<TransactionBloc>().add(GetTransactionEvent(id: widget.id));

    // Start animation after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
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
                    if (state is TransactionLoading) {
                      return _buildShimmerLoading(colors);
                    } else if (state is TransactionLoaded) {
                      return _buildTransactionDetails(context, state.transaction, l10n, colors);
                    } else if (state is TransactionError) {
                      return _buildErrorState(context, state, l10n, colors);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(AppColors colors) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDarkMode ? colors.surface : colors.textSecondary.withAlpha(51);
    final highlightColor = isDarkMode ? colors.textSecondary.withAlpha(76) : colors.surface;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header shimmer
            Container(
              padding: EdgeInsets.all(28.w),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 32.h,
                          width: 250.w,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          height: 20.h,
                          width: 150.w,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 44.h,
                    width: 120.w,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 32.h),

            // Info cards shimmer
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 120.h,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Container(
                    height: 120.h,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 32.h),

            // Details card shimmer
            Container(
              height: 300.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
            SizedBox(height: 32.h),

            // Provider response shimmer
            Container(
              height: 200.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, TransactionError state, AppLocalizations l10n, AppColors colors) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        margin: EdgeInsets.all(24.w),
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
              l10n.failedToLoadTransactionDetails,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<TransactionBloc>().add(
                      GetTransactionEvent(id: widget.id),
                    );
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
                SizedBox(width: 16.w),
                OutlinedButton.icon(
                  onPressed: () => context.go('/admin/transactions'),
                  icon: Icon(Icons.arrow_back_rounded, size: 18.sp),
                  label: Text(l10n.backToList),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.primary),
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionDetails(
      BuildContext context,
      TransactionEntity transaction,
      AppLocalizations l10n,
      AppColors colors,
      ) {
    final dateFormat = DateFormat('MMMM dd, yyyy - HH:mm:ss');
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    DateTime? createdAt;
    try {
      createdAt = DateTime.parse(transaction.createdAt);
    } catch (_) {
      createdAt = DateTime.now();
    }

    final formattedDate = dateFormat.format(createdAt);

    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with back button
          _buildHeader(context, transaction, l10n, colors),
          SizedBox(height: 32.h),

          // Quick info cards
          Row(
            children: [
              _buildInfoCard(
                icon: Icons.attach_money_rounded,
                title: l10n.amount,
                value: currencyFormat.format(transaction.amount),
                color: colors.success,
                colors: colors,
              ),
              SizedBox(width: 16.w),
              _buildInfoCard(
                icon: _getStatusIcon(transaction.status),
                title: l10n.status,
                value: _formatStatus(transaction.status, l10n),
                color: _getStatusColor(transaction.status, colors),
                colors: colors,
              ),
            ],
          ),
          SizedBox(height: 32.h),

          // Transaction details card
          _buildDetailsCard(context, transaction, l10n, formattedDate, colors),
          SizedBox(height: 32.h),

          // Provider response card (if available)
          if (transaction.providerResponse.isNotEmpty) ...[
            _buildProviderResponseCard(context, transaction, l10n, colors),
            SizedBox(height: 32.h),
          ],

          // Actions
          _buildActionButtons(context, transaction, l10n, colors),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context,
      TransactionEntity transaction,
      AppLocalizations l10n,
      AppColors colors,
      ) {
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
                  l10n.transactionDetails,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '#${transaction.id}',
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
            child: InkWell(
              onTap: () => context.go('/admin/transactions'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.arrow_back_rounded,
                    color: colors.surface,
                    size: 18.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Back',
                    style: AppTextStyles.button.copyWith(
                      color: colors.surface,
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required AppColors colors,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Container(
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
                ? color.withAlpha(38)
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
                    color: color.withAlpha(51),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 20.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Text(
              value,
              style: AppTextStyles.h4.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(
      BuildContext context,
      TransactionEntity transaction,
      AppLocalizations l10n,
      String formattedDate,
      AppColors colors,
      ) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.transactionDetails,
            style: AppTextStyles.h4.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 24.h),

          _buildDetailRow(
            label: l10n.transactionId,
            value: transaction.id,
            colors: colors,
          ),
          _buildDetailRow(
            label: l10n.providerTransactionId,
            value: transaction.transactionId.isEmpty ? l10n.notAvailable : transaction.transactionId,
            colors: colors,
          ),
          _buildDetailRow(
            label: l10n.orderId,
            value: transaction.orderId,
            colors: colors,
            isLink: true,
            onTap: () => context.go('/admin/orders/${transaction.orderId}'),
          ),
          _buildDetailRow(
            label: l10n.userId,
            value: transaction.userId,
            colors: colors,
            isLink: true,
            onTap: () => context.go('/admin/users/${transaction.userId}'),
          ),
          _buildDetailRow(
            label: l10n.paymentMethod,
            value: _formatPaymentMethod(transaction.paymentMethod),
            colors: colors,
          ),
          _buildDetailRow(
            label: l10n.date,
            value: formattedDate,
            colors: colors,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildProviderResponseCard(
      BuildContext context,
      TransactionEntity transaction,
      AppLocalizations l10n,
      AppColors colors,
      ) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.providerResponse,
            style: AppTextStyles.h4.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 24.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: isDarkMode
                  ? colors.textPrimary.withAlpha(20)
                  : colors.textSecondary.withAlpha(25),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isDarkMode
                    ? colors.textSecondary.withAlpha(76)
                    : colors.textSecondary.withAlpha(51),
                width: 1,
              ),
            ),
            child: Text(
              transaction.providerResponse,
              style: AppTextStyles.bodyMedium.copyWith(
                fontFamily: 'monospace',
                color: colors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context,
      TransactionEntity transaction,
      AppLocalizations l10n,
      AppColors colors,
      ) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => context.go('/admin/orders/${transaction.orderId}'),
            icon: Icon(Icons.receipt_long_rounded, size: 20.sp),
            label: Text(l10n.viewOrder),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.surface,
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              elevation: 0,
              shadowColor: Colors.transparent,
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context.go('/admin/transactions'),
            icon: Icon(Icons.list_rounded, size: 20.sp),
            label: Text(l10n.backToList),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.primary,
              side: BorderSide(color: colors.primary, width: 1.5),
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    required AppColors colors,
    bool isLink = false,
    bool isLast = false,
    VoidCallback? onTap,
  }) {
    return Container(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 20.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160.w,
            child: Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: isLink && onTap != null
                ? GestureDetector(
              onTap: onTap,
              child: Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                ),
              ),
            )
                : Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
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

  Color _getStatusColor(String status, AppColors colors) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'success':
      case 'paid':
        return colors.success;
      case 'pending':
        return colors.secondary; // Using secondary for pending
      case 'failed':
      case 'canceled':
      case 'cancelled':
        return colors.error;
      case 'refunded':
        return colors.primary; // Using primary for refunded
      default:
        return colors.textSecondary;
    }
  }

  String _formatStatus(String status, AppLocalizations l10n) {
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
        return status.toUpperCase();
    }
  }

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'card':
        return 'Credit/Debit Card';
      case 'paypal':
        return 'PayPal';
      case 'khalti':
        return 'Khalti';
      case 'esewa':
        return 'eSewa';
      case 'cod':
        return 'Cash On Delivery';
      case 'bank_transfer':
        return 'Bank Transfer';
      case 'mobile_banking':
        return 'Mobile Banking';
      default:
        return method.replaceAll('_', ' ').toUpperCase();
    }
  }
}