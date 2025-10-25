import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../../../../core/utils/number_format_utils.dart';

class RecentOrdersTable extends StatelessWidget {
  final List<RecentOrder> orders;
  final Function(String orderId) onOrderTap;
  final Future<void> Function(String orderId, String newStatus) onStatusUpdate;

  const RecentOrdersTable({
    Key? key,
    required this.orders,
    required this.onOrderTap,
    required this.onStatusUpdate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: colors.textPrimary.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.textPrimary.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: -5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: _buildTableContent(context, colors),
          ),
        ),
      ),
    );
  }

  Widget _buildTableContent(BuildContext context, dynamic colors) {
    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 64.sp,
                color: colors.textSecondary,
              ),
              SizedBox(height: 16.h),
              Text(
                'No recent orders',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final locale = Localizations.localeOf(context).languageCode;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 1200.w,
        ),
        child: DataTable(
          headingRowColor: MaterialStateProperty.resolveWith<Color?>(
                (Set<MaterialState> states) => colors.textPrimary.withOpacity(0.05),
          ),
          dataRowColor: MaterialStateProperty.resolveWith<Color?>(
                (Set<MaterialState> states) => states.contains(MaterialState.selected)
                ? colors.textPrimary.withOpacity(0.1)
                : null,
          ),
          headingRowHeight: 55.h,
          dataRowMinHeight: 65.h,
          dataRowMaxHeight: 70.h,
          columnSpacing: 28.w,
          horizontalMargin: 20.w,
          columns: [
            DataColumn(
              label: Text('ID', style: _headingStyle(colors)),
            ),
            DataColumn(
              label: Text('Customer', style: _headingStyle(colors)),
            ),
            DataColumn(
              label: Text('Date', style: _headingStyle(colors)),
            ),
            DataColumn(
              label: Text('Amount', style: _headingStyle(colors)),
            ),
            DataColumn(
              label: Text('Payment', style: _headingStyle(colors)),
            ),
            DataColumn(
              label: Text('Status', style: _headingStyle(colors)),
            ),
            DataColumn(
              label: Text('Actions', style: _headingStyle(colors)),
            ),
          ],
          rows: List.generate(
            orders.length > 5 ? 5 : orders.length,
                (index) {
              final order = orders[index];
              final date = _formatDate(order.createdAt);
              return DataRow(
                onSelectChanged: (_) => onOrderTap(order.id),
                cells: [
                  DataCell(
                    Text(
                      '#${NumberFormatUtils.formatNumber(int.tryParse(order.id.padLeft(5, '0')) ?? 0, locale)}',
                      style: _cellStyle(colors),
                    ),
                  ),
                  DataCell(
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16.r,
                          backgroundColor: colors.primary.withOpacity(0.1),
                          child: Text(
                            order.userName.isNotEmpty
                                ? order.userName[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          order.userName,
                          style: _cellStyle(colors),
                        ),
                      ],
                    ),
                  ),
                  DataCell(
                    Text(date, style: _cellStyle(colors)),
                  ),
                  DataCell(
                    Text(
                      NumberFormatUtils.formatCurrency(order.totalAmount, locale),
                      style: _cellStyle(colors, bold: true),
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: order.paymentMethod.toLowerCase() == 'esewa'
                            ? Colors.green.withOpacity(0.1)
                            : Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        order.paymentMethod.toUpperCase(),
                        style: TextStyle(
                          color: order.paymentMethod.toLowerCase() == 'esewa'
                              ? Colors.green
                              : Colors.blue,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  DataCell(_buildStatusBadge(context, order.orderStatus, colors)),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.visibility,
                            size: 20.sp,
                            color: colors.primary,
                          ),
                          onPressed: () => onOrderTap(order.id),
                          tooltip: 'View details',
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(
                            Icons.more_vert,
                            size: 20.sp,
                            color: colors.textSecondary,
                          ),
                          onSelected: (newStatus) {
                            onStatusUpdate(order.id, newStatus);
                          },
                          itemBuilder: (context) => [
                            _buildPopupMenuItem('pending', 'Pending', Colors.orange),
                            _buildPopupMenuItem('processing', 'Processing', Colors.blue),
                            _buildPopupMenuItem('shipped', 'Shipped', Colors.indigo),
                            _buildPopupMenuItem('delivered', 'Delivered', Colors.green),
                            _buildPopupMenuItem('cancelled', 'Cancelled', Colors.red),
                            _buildPopupMenuItem('returned', 'Returned', Colors.purple),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem(String value, String label, Color color) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Container(
            width: 12.w,
            height: 12.h,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 8.w),
          Text(label),
        ],
      ),
    );
  }

  TextStyle _headingStyle(dynamic colors) {
    return TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 15.sp,
      color: colors.textPrimary,
      letterSpacing: 0.3,
    );
  }

  TextStyle _cellStyle(dynamic colors, {bool bold = false}) {
    return TextStyle(
      fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
      fontSize: 13.5.sp,
      color: colors.textPrimary,
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status, dynamic colors) {
    Color color;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'completed':
      case 'delivered':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'processing':
        color = Colors.blue;
        icon = Icons.sync;
        break;
      case 'shipped':
        color = Colors.orange;
        icon = Icons.local_shipping;
        break;
      case 'cancelled':
        color = Colors.red;
        icon = Icons.cancel;
        break;
      case 'returned':
        color = Colors.purple;
        icon = Icons.keyboard_return;
        break;
      default:
        color = Colors.grey;
        icon = Icons.hourglass_empty;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: color),
          SizedBox(width: 5.w),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM d, y').format(date);
    } catch (e) {
      return dateString;
    }
  }
}