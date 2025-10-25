import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';

class PaymentMethodSelector extends StatelessWidget {
  final String selectedMethod;
  final Function(String) onMethodSelected;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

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
                Icons.payment,
                size: 24.r,
                color: context.colors.textPrimary,
              ),
              SizedBox(width: 8.w),
              Text(
                l10n.paymentMethod,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Cash on Delivery
          _buildPaymentOption(
            context: context,
            value: 'cash_on_delivery',
            title: l10n.cashOnDelivery,
            subtitle: l10n.payWhenYouReceive,
            icon: Icons.money,
            isDarkMode: isDarkMode,
          ),

          SizedBox(height: 12.h),

          // eSewa
          _buildPaymentOption(
            context: context,
            value: 'esewa',
            title: 'eSewa',
            subtitle: l10n.payWithEsewa,
            icon: Icons.account_balance_wallet,
            isDarkMode: isDarkMode,
            iconColor: const Color(0xFF60BB46),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required BuildContext context,
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDarkMode,
    Color? iconColor,
  }) {
    final isSelected = selectedMethod == value;

    return GestureDetector(
      onTap: () => onMethodSelected(value),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDarkMode
              ? Colors.white.withOpacity(0.1)
              : Colors.black.withOpacity(0.05))
              : (isDarkMode
              ? Colors.white.withOpacity(0.03)
              : Colors.black.withOpacity(0.02)),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected
                ? (isDarkMode ? Colors.white : Colors.black)
                : context.colors.textSecondary.withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 20.r,
              color: isSelected
                  ? (isDarkMode ? Colors.white : Colors.black)
                  : context.colors.textSecondary,
            ),
            SizedBox(width: 12.w),
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: (iconColor ?? context.colors.primary)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                icon,
                size: 20.r,
                color: iconColor ?? context.colors.primary,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}