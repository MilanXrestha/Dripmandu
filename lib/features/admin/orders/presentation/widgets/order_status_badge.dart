import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderStatusBadge extends StatelessWidget {
  final String status;
  final bool showLabel; // NEW: Option to show/hide label

  const OrderStatusBadge({
    super.key,
    required this.status,
    this.showLabel = true, // Default to show label
  });

  @override
  Widget build(BuildContext context) {
    final statusInfo = _getStatusInfo(status);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: statusInfo.color.withAlpha(25),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: statusInfo.color.withAlpha(76),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusInfo.icon,
            size: 16.sp,
            color: statusInfo.color,
          ),
          SizedBox(width: 6.w),
          // Show label if enabled
          if (showLabel) ...[
            Text(
              'Order Status: ',
              style: TextStyle(
                color: statusInfo.color.withAlpha(180),
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          Text(
            _capitalizeFirstLetter(status),
            style: TextStyle(
              color: statusInfo.color,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  StatusInfo _getStatusInfo(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return StatusInfo(
          color: const Color(0xFF3B82F6), // Blue
          icon: Icons.hourglass_empty_rounded,
        );
      case 'processing':
        return StatusInfo(
          color: const Color(0xFFF59E0B), // Orange
          icon: Icons.settings_rounded,
        );
      case 'shipped':
        return StatusInfo(
          color: const Color(0xFF8B5CF6), // Purple
          icon: Icons.local_shipping_rounded,
        );
      case 'delivered':
        return StatusInfo(
          color: const Color(0xFF10B981), // Green
          icon: Icons.check_circle_rounded,
        );
      case 'cancelled':
        return StatusInfo(
          color: const Color(0xFFEF4444), // Red
          icon: Icons.cancel_rounded,
        );
      case 'returned':
        return StatusInfo(
          color: const Color(0xFFFBBF24), // Amber
          icon: Icons.assignment_return_rounded,
        );
      case 'refunded':
        return StatusInfo(
          color: const Color(0xFF14B8A6), // Teal
          icon: Icons.attach_money_rounded,
        );
      default:
        return StatusInfo(
          color: Colors.grey,
          icon: Icons.help_outline_rounded,
        );
    }
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

class StatusInfo {
  final Color color;
  final IconData icon;

  StatusInfo({
    required this.color,
    required this.icon,
  });
}