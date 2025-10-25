import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/cart/domain/entities/cart_entity.dart';

class CartSummary extends StatelessWidget {
  final CartEntity cart;
  final bool isNepali;

  const CartSummary({
    super.key,
    required this.cart,
    this.isNepali = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final locale = isNepali ? 'ne' : 'en';

    // Calculate VAT and totals
    final subtotal = cart.total;
    final vat = subtotal * 0.13; // 13% VAT
    final grandTotal = subtotal + vat;

    // Calculate savings
    double savings = 0.0;
    for (var item in cart.items) {
      if (item.discountPrice != null &&
          item.discountPrice! > 0 &&
          item.discountPrice! < item.price) {
        savings += (item.price - item.discountPrice!) * item.quantity;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Savings (if any)
              if (savings > 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.youSaved,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: context.colors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '- ${NumberFormatUtils.formatCurrency(savings, locale)}',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: context.colors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
              ],

              // Subtotal
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.subtotal,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: context.colors.textSecondary,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    NumberFormatUtils.formatCurrency(subtotal, locale),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 8.h),

              // VAT (13%)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isNepali ? 'VAT (१३%)' : 'VAT (13%)',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: context.colors.textSecondary,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    NumberFormatUtils.formatCurrency(vat, locale),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              Divider(height: 1.h, color: context.colors.textSecondary.withOpacity(0.2)),

              SizedBox(height: 12.h),

              // Grand Total (with VAT)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.total,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    NumberFormatUtils.formatCurrency(grandTotal, locale),
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black,
                      height: 1.2,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              // Checkout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: cart.items.isNotEmpty
                      ? () {
                    context.push('/checkout');
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDarkMode ? Colors.white : Colors.black,
                    foregroundColor: isDarkMode ? Colors.black : Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_bag_outlined,
                        size: 20.r,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        l10n.proceedToCheckout,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}