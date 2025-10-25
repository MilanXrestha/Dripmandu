import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/assets.gen.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../../../../core/utils/number_format_utils.dart';

class OrderStatusCards extends StatelessWidget {
  final OrderStatusCounts orderStatusCounts;
  final Function(String status) onStatusTap;

  const OrderStatusCards({
    super.key,
    required this.orderStatusCounts,
    required this.onStatusTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = Localizations.localeOf(context).languageCode;

    final statusData = [
      {
        'title': 'Pending',
        'count': orderStatusCounts.pending,
        'color': Colors.orange,
        'icon': Assets.icons.svg.icPending,
        'status': 'pending',
      },
      {
        'title': 'Processing',
        'count': orderStatusCounts.processing,
        'color': Colors.blue,
        'icon': Assets.icons.svg.icProcessing,
        'status': 'processing',
      },
      {
        'title': 'Shipped',
        'count': orderStatusCounts.shipped,
        'color': Colors.indigo,
        'icon': Assets.icons.svg.icShipped,
        'status': 'shipped',
      },
      {
        'title': 'Delivered',
        'count': orderStatusCounts.delivered,
        'color': Colors.green,
        'icon': Assets.icons.svg.icDelivered,
        'status': 'delivered',
      },
      {
        'title': 'Cancelled',
        'count': orderStatusCounts.cancelled,
        'color': Colors.red,
        'icon': Assets.icons.svg.icCancelled,
        'status': 'cancelled',
      },
      {
        'title': 'Returned',
        'count': orderStatusCounts.returned,
        'color': Colors.purple,
        'icon': Assets.icons.svg.icReturned,
        'status': 'returned',
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final containerWidth = constraints.maxWidth;
        final cardWidth = (containerWidth - (5 * 12.w)) / 6;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: statusData.map((data) {
            return _buildStatusCard(
              context: context,
              title: data['title'] as String,
              count: data['count'] as int,
              color: data['color'] as Color,
              icon: data['icon'] as SvgGenImage,
              colors: colors,
              width: cardWidth,
              locale: locale,
              onTap: () => onStatusTap(data['status'] as String),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildStatusCard({
    required BuildContext context,
    required String title,
    required int count,
    required Color color,
    required SvgGenImage icon,
    required dynamic colors,
    required double width,
    required String locale,
    required VoidCallback onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: isDarkMode ? colors.surface : Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              if (!isDarkMode)
                BoxShadow(
                  color: color.withOpacity(0.15),
                  blurRadius: 8,
                  spreadRadius: 0,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10.r),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: SvgPicture.asset(
                  icon.path,
                  width: 16.w,
                  height: 16.h,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                NumberFormatUtils.formatNumber(count, locale),
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.9)
                      : colors.textPrimary.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}