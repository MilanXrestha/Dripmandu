import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';

class OrderSummaryCard extends StatelessWidget {
  final double subtotal;
  final double vat;
  final double total;
  final bool isNepali;

  const OrderSummaryCard({
    super.key,
    required this.subtotal,
    required this.vat,
    required this.total,
    this.isNepali = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final locale = isNepali ? 'ne' : 'en';

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.colors.textSecondary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.receipt_long,
                size: 24.r,
                color: context.colors.textPrimary,
              ),
              SizedBox(width: 8.w),
              Text(
                l10n.orderSummary,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Subtotal
          _buildRow(
            context: context,
            label: l10n.subtotal,
            value: NumberFormatUtils.formatCurrency(subtotal, locale),
          ),

          SizedBox(height: 12.h),

          // VAT
          _buildRow(
            context: context,
            label: isNepali ? 'VAT (१३%)' : 'VAT (13%)',
            value: NumberFormatUtils.formatCurrency(vat, locale),
          ),

          SizedBox(height: 12.h),

          Divider(
            height: 1.h,
            color: context.colors.textSecondary.withOpacity(0.2),
          ),

          SizedBox(height: 12.h),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.total,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: context.colors.textPrimary,
                ),
              ),
              Text(
                NumberFormatUtils.formatCurrency(total, locale),
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow({
    required BuildContext context,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: context.colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: context.colors.textPrimary,
          ),
        ),
      ],
    );
  }
}