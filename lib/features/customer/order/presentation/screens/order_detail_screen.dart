import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../core/resources/app_colors.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/orders/domain/entities/order_entity.dart';
import '../../../../admin/orders/presentation/widgets/order_detail_shimmer.dart';
import '../bloc/customer_order_bloc.dart';
import '../bloc/customer_order_event.dart';
import '../bloc/customer_order_state.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({
    Key? key,
    required this.orderId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';
    final locale = isNepali ? 'ne' : 'en';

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
          l10n.orderDetails,
          style: AppTextStyles.h4.copyWith(color: colors.textPrimary),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.copy, color: colors.textPrimary),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: orderId));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Order ID copied!'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CustomerOrderBloc, CustomerOrderState>(
        builder: (context, state) {
          if (state is CustomerOrderLoading) {
            return const OrderDetailShimmer(); // Shimmer instead of spinner
          }

          if (state is CustomerOrderError) {
            return _buildErrorView(state.message, colors, l10n, context);
          }

          if (state is CustomerOrderDetailLoaded) {
            return _buildOrderDetail(state.order, colors, l10n, locale);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildOrderDetail(
      OrderEntity order,
      AppColors colors,
      AppLocalizations l10n,
      String locale,
      ) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Status Card
          _buildStatusCard(order, colors, l10n),
          SizedBox(height: 16.h),

          // Order Info Card
          _buildInfoCard(order, colors, l10n),
          SizedBox(height: 16.h),

          // Items Section
          _buildItemsSection(order, colors, l10n, locale),
          SizedBox(height: 16.h),

          // Shipping Address
          if (order.shippingAddress != null)
            _buildShippingAddress(order, colors, l10n),
          SizedBox(height: 16.h),

          // Price Summary
          _buildPriceSummary(order, colors, l10n, locale),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
      OrderEntity order,
      AppColors colors,
      AppLocalizations l10n,
      ) {
    final statusColor = _getStatusColor(order.orderStatus, colors);

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            statusColor.withOpacity(0.1),
            statusColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            _getStatusIcon(order.orderStatus),
            size: 48.sp,
            color: statusColor,
          ),
          SizedBox(height: 12.h),
          Text(
            _getStatusText(order.orderStatus),
            style: AppTextStyles.h5.copyWith(
              color: statusColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            _getStatusDescription(order.orderStatus, l10n),
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
      OrderEntity order,
      AppColors colors,
      AppLocalizations l10n,
      ) {
    return Container(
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
          Text(
           " Order Information",
            style: AppTextStyles.h6.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16.h),
          _buildInfoRow(
            Icons.receipt_long,
            l10n.orderNumber,
            order.formattedOrderNumber,
            colors,
          ),
          SizedBox(height: 12.h),
          _buildInfoRow(
            Icons.calendar_today,
            l10n.orderedOn,
            _formatDate(order.createdAt),
            colors,
          ),
          SizedBox(height: 12.h),
          _buildInfoRow(
            Icons.payment,
            l10n.paymentMethod,
            _formatPaymentMethod(order.paymentMethod),
            colors,
          ),
          SizedBox(height: 12.h),
          _buildInfoRow(
            Icons.account_balance_wallet,
            l10n.paymentStatus,
            _getStatusText(order.paymentStatus),
            colors,
            valueColor: _getStatusColor(order.paymentStatus, colors),
          ),
          if (order.transactionId.isNotEmpty) ...[
            SizedBox(height: 12.h),
            _buildInfoRow(
              Icons.receipt,
              'Transaction ID',
              order.transactionId,
              colors,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      IconData icon,
      String label,
      String value,
      AppColors colors, {
        Color? valueColor,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20.sp, color: colors.textSecondary),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: valueColor ?? colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemsSection(
      OrderEntity order,
      AppColors colors,
      AppLocalizations l10n,
      String locale,
      ) {
    return Container(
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
          Text(
            '${l10n.items} (${order.items.length})',
            style: AppTextStyles.h6.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16.h),
          ...order.items.map((item) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: _buildOrderItem(item, colors, locale),
          )),
        ],
      ),
    );
  }

  Widget _buildOrderItem(
      OrderItemEntity item,
      AppColors colors,
      String locale,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product Image
        Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            color: colors.textSecondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
            image: item.imageUrl.isNotEmpty
                ? DecorationImage(
              image: NetworkImage(item.imageUrl),
              fit: BoxFit.cover,
            )
                : null,
          ),
          child: item.imageUrl.isEmpty
              ? Icon(
            Icons.image,
            color: colors.textSecondary,
            size: 30.sp,
          )
              : null,
        ),
        SizedBox(width: 12.w),
        // Product Details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4.h),
              if (item.size.isNotEmpty || item.color.isNotEmpty)
                Text(
                  [
                    if (item.size.isNotEmpty) 'Size: ${item.size}',
                    if (item.color.isNotEmpty) 'Color: ${item.color}',
                  ].join(' • '),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              SizedBox(height: 4.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    NumberFormatUtils.formatCurrency(item.unitPrice, locale),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    'x${item.quantity}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    NumberFormatUtils.formatCurrency(item.totalPrice, locale),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShippingAddress(
      OrderEntity order,
      AppColors colors,
      AppLocalizations l10n,
      ) {
    final address = order.shippingAddress!;

    return Container(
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
            children: [
              Icon(Icons.location_on, color: colors.primary, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                l10n.shippingAddress,
                style: AppTextStyles.h6.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            address.fullName,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            address.phoneNumber,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            [
              address.addressLine1,
              if (address.addressLine2?.isNotEmpty ?? false)
                address.addressLine2!,
              address.city,
              address.state,
              address.postalCode,
              address.country,
            ].join(', '),
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSummary(
      OrderEntity order,
      AppColors colors,
      AppLocalizations l10n,
      String locale,
      ) {
    final subtotal = order.totalAmount / 1.13; // Remove VAT
    final vat = order.totalAmount - subtotal;

    return Container(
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
          Text(
            "Price Summary",
            style: AppTextStyles.h6.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16.h),
          _buildPriceRow(
            l10n.subtotal,
            NumberFormatUtils.formatCurrency(subtotal, locale),
            colors,
          ),
          SizedBox(height: 8.h),
          _buildPriceRow(
            l10n.vat,
            NumberFormatUtils.formatCurrency(vat, locale),
            colors,
          ),
          SizedBox(height: 8.h),
          Divider(color: colors.textSecondary.withOpacity(0.2)),
          SizedBox(height: 8.h),
          _buildPriceRow(
            l10n.total,
            NumberFormatUtils.formatCurrency(order.totalAmount, locale),
            colors,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(
      String label,
      String value,
      AppColors colors, {
        bool isTotal = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: (isTotal ? AppTextStyles.bodyLarge : AppTextStyles.bodyMedium)
              .copyWith(
            color: isTotal ? colors.textPrimary : colors.textSecondary,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: (isTotal ? AppTextStyles.h5 : AppTextStyles.bodyMedium)
              .copyWith(
            color: isTotal ? colors.primary : colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorView(
      String message,
      AppColors colors,
      AppLocalizations l10n,
      BuildContext context,
      ) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80.sp, color: colors.error),
            SizedBox(height: 24.h),
            Text(
              l10n.failedToLoad,
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () {
                context
                    .read<CustomerOrderBloc>()
                    .add(LoadOrderDetailEvent(orderId));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(l10n.retry, style: AppTextStyles.buttonLarge),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status, AppColors colors) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
      case 'confirmed':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
      case 'completed':
        return colors.success;
      case 'cancelled':
      case 'returned':
      case 'refunded':
        return colors.error;
      default:
        return colors.textSecondary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'processing':
      case 'confirmed':
        return Icons.inventory;
      case 'shipped':
        return Icons.local_shipping;
      case 'delivered':
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
      case 'returned':
      case 'refunded':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusText(String status) {
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  String _getStatusDescription(String status, AppLocalizations l10n) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Your order is being processed';
      case 'processing':
      case 'confirmed':
        return 'Your order has been confirmed';
      case 'shipped':
        return 'Your order is on the way';
      case 'delivered':
      case 'completed':
        return 'Your order has been delivered';
      case 'cancelled':
        return 'This order was cancelled';
      case 'returned':
        return 'This order was returned';
      case 'refunded':
        return 'This order was refunded';
      default:
        return '';
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM dd, yyyy • hh:mm a').format(date);
    } catch (e) {
      return dateString;
    }
  }

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cod':
        return 'Cash on Delivery';
      case 'esewa':
        return 'eSewa';
      default:
        return method;
    }
  }
}