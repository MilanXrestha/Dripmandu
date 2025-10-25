import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentMethodBadge extends StatelessWidget {
  final String method;
  final bool showLabel; // NEW: Option to show/hide label

  const PaymentMethodBadge({
    super.key,
    required this.method,
    this.showLabel = true, // Default to show label
  });

  @override
  Widget build(BuildContext context) {
    final methodInfo = _getMethodInfo(method);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: methodInfo.color.withAlpha(25),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            methodInfo.icon,
            size: 14.sp,
            color: methodInfo.color,
          ),
          SizedBox(width: 6.w),
          // Show label if enabled
          if (showLabel) ...[
            Text(
              'Payment: ',
              style: TextStyle(
                color: methodInfo.color.withAlpha(180),
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          Flexible(
            child: Text(
              methodInfo.label,
              style: TextStyle(
                color: methodInfo.color,
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  MethodInfo _getMethodInfo(String method) {
    switch (method.toLowerCase()) {
      case 'card':
      case 'credit_card':
      case 'debit_card':
        return MethodInfo(
          color: const Color(0xFF3B82F6), // Blue
          icon: Icons.credit_card_rounded,
          label: 'Card',
        );
      case 'paypal':
        return MethodInfo(
          color: const Color(0xFF0070BA), // PayPal Blue
          icon: Icons.account_balance_wallet_rounded,
          label: 'PayPal',
        );
      case 'cash':
      case 'cod':
      case 'cash_on_delivery':
        return MethodInfo(
          color: const Color(0xFF10B981), // Green
          icon: Icons.money_rounded,
          label: 'COD',
        );
      case 'khalti':
        return MethodInfo(
          color: const Color(0xFF5C2D91), // Purple
          icon: Icons.account_balance_wallet_rounded,
          label: 'Khalti',
        );
      case 'esewa':
        return MethodInfo(
          color: const Color(0xFF60BB46), // eSewa Green
          icon: Icons.account_balance_wallet_rounded,
          label: 'eSewa',
        );
      default:
        return MethodInfo(
          color: Colors.grey,
          icon: Icons.help_outline_rounded,
          label: _capitalizeFirstLetter(method),
        );
    }
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

class MethodInfo {
  final Color color;
  final IconData icon;
  final String label;

  MethodInfo({
    required this.color,
    required this.icon,
    required this.label,
  });
}