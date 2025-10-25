import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import 'package:quick_cart/core/resources/app_text_styles.dart';
import 'package:quick_cart/core/resources/app_colors.dart';
import '../../domain/entities/order_entity.dart';
import 'order_status_badge.dart';
import 'payment_method_badge.dart';

class OrderListItem extends StatelessWidget {
  final OrderEntity order;
  final VoidCallback onTap;
  final Function(String) onStatusUpdate;

  const OrderListItem({
    super.key,
    required this.order,
    required this.onTap,
    required this.onStatusUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM dd, yyyy · HH:mm');
    final createdDate = DateTime.tryParse(order.createdAt);
    final formattedDate = createdDate != null
        ? dateFormat.format(createdDate)
        : order.createdAt;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(51)
              : Colors.grey.withAlpha(38),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20.r),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row - Order Number & Status Menu
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          // Order Icon
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  colors.primary,
                                  colors.primary.withAlpha(200),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.primary.withAlpha(76),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              size: 24.sp,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 16.w),
                          // Order Number & Date
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.formattedOrderNumber,
                                  style: AppTextStyles.h5.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                    fontSize: 18.sp,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.access_time_rounded,
                                      size: 14.sp,
                                      color: colors.textSecondary,
                                    ),
                                    SizedBox(width: 4.w),
                                    Flexible(
                                      child: Text(
                                        formattedDate,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          fontSize: 13.sp,
                                          color: colors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    // Status Menu
                    _buildStatusDropdown(context, colors),
                  ],
                ),

                SizedBox(height: 20.h),

                // Order Status Badge (Full Width)
                OrderStatusBadge(status: order.orderStatus, showLabel: true),

                SizedBox(height: 20.h),

                // Divider
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        isDarkMode
                            ? Colors.white.withAlpha(25)
                            : Colors.grey.withAlpha(51),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // Order Details Grid
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        context,
                        Icons.person_outline_rounded,
                        'Customer',
                        'ID: ${_truncateId(order.userId)}',
                        colors,
                        isDarkMode,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildInfoCard(
                        context,
                        Icons.credit_card_rounded,
                        'Payment',
                        _capitalizeFirstLetter(order.paymentMethod),
                        colors,
                        isDarkMode,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12.h),

                Row(
                  children: [
                    Expanded(
                      child: _buildPaymentStatusCard(
                        context,
                        order.paymentStatus,
                        colors,
                        isDarkMode,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildInfoCard(
                        context,
                        Icons.location_on_outlined,
                        'Shipping',
                        order.shippingAddress?.city ?? 'N/A',
                        colors,
                        isDarkMode,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20.h),

                // Divider
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        isDarkMode
                            ? Colors.white.withAlpha(25)
                            : Colors.grey.withAlpha(51),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // Total Amount (Highlighted)
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.primary.withAlpha(25),
                        colors.primary.withAlpha(38),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: colors.primary.withAlpha(100),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: colors.primary.withAlpha(51),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Icon(
                              Icons.payments_rounded,
                              size: 20.sp,
                              color: colors.primary,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            'Total Amount',
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Rs. ${order.totalAmount.toStringAsFixed(2)}',
                        style: AppTextStyles.h4.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                          fontSize: 20.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      BuildContext context,
      IconData icon,
      String label,
      String value,
      AppColors colors,
      bool isDarkMode,
      ) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDarkMode
            ? colors.surface.withAlpha(100)
            : Colors.grey.withAlpha(25),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(25)
              : Colors.grey.withAlpha(51),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16.sp,
                color: colors.textSecondary,
              ),
              SizedBox(width: 6.w),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 11.sp,
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentStatusCard(
      BuildContext context,
      String status,
      AppColors colors,
      bool isDarkMode,
      ) {
    final statusColor = _getPaymentStatusColor(status);
    final statusIcon = _getPaymentStatusIcon(status);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(25),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: statusColor.withAlpha(76),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 16.sp,
                color: colors.textSecondary,
              ),
              SizedBox(width: 6.w),
              Text(
                'Payment Status',
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 11.sp,
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(
                statusIcon,
                size: 14.sp,
                color: statusColor,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  _capitalizeFirstLetter(status),
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDropdown(BuildContext context, AppColors colors) {
    return PopupMenuButton<String>(
      tooltip: 'Update Status',
      icon: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: colors.primary.withAlpha(25),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: colors.primary.withAlpha(76),
            width: 1,
          ),
        ),
        child: Icon(
          Icons.more_vert_rounded,
          color: colors.primary,
          size: 20.sp,
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      onSelected: (String newStatus) {
        if (newStatus != order.orderStatus) {
          onStatusUpdate(newStatus);
        }
      },
      itemBuilder: (context) => [
        _buildMenuItem(
          'pending',
          'Pending',
          Icons.hourglass_empty_rounded,
          order.orderStatus == 'pending',
          colors,
        ),
        _buildMenuItem(
          'processing',
          'Processing',
          Icons.settings_rounded,
          order.orderStatus == 'processing',
          colors,
        ),
        _buildMenuItem(
          'shipped',
          'Shipped',
          Icons.local_shipping_rounded,
          order.orderStatus == 'shipped',
          colors,
        ),
        _buildMenuItem(
          'delivered',
          'Delivered',
          Icons.check_circle_rounded,
          order.orderStatus == 'delivered',
          colors,
        ),
        _buildMenuItem(
          'cancelled',
          'Cancelled',
          Icons.cancel_rounded,
          order.orderStatus == 'cancelled',
          colors,
        ),
        _buildMenuItem(
          'returned',
          'Returned',
          Icons.assignment_return_rounded,
          order.orderStatus == 'returned',
          colors,
        ),
        _buildMenuItem(
          'refunded',
          'Refunded',
          Icons.attach_money_rounded,
          order.orderStatus == 'refunded',
          colors,
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildMenuItem(
      String value,
      String text,
      IconData icon,
      bool isSelected,
      AppColors colors,
      ) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18.sp,
            color: isSelected ? colors.primary : null,
          ),
          SizedBox(width: 12.w),
          Text(
            text,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? colors.primary : null,
            ),
          ),
          if (isSelected) ...[
            const Spacer(),
            Icon(
              Icons.check_rounded,
              size: 18.sp,
              color: colors.primary,
            ),
          ],
        ],
      ),
    );
  }

  Color _getPaymentStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return const Color(0xFF10B981);
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'failed':
        return const Color(0xFFEF4444);
      case 'refunded':
        return const Color(0xFF8B5CF6);
      default:
        return Colors.grey;
    }
  }

  IconData _getPaymentStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Icons.check_circle_rounded;
      case 'pending':
        return Icons.schedule_rounded;
      case 'failed':
        return Icons.error_rounded;
      case 'refunded':
        return Icons.monetization_on_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  String _truncateId(String id) {
    if (id.length <= 8) return id;
    return '${id.substring(0, 8)}...';
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}