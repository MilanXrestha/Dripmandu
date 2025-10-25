import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_state.dart';

class NotificationBadge extends StatelessWidget {
  final VoidCallback onTap;
  final Color? badgeColor;

  const NotificationBadge({
    super.key,
    required this.onTap,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<CustomerDataBloc, CustomerDataState>(
      builder: (context, state) {
        final unreadCount = state.notificationUnreadCount;

        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.05)
                  : Colors.black.withOpacity(0.03),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.08)
                    : Colors.black.withOpacity(0.06),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                // SVG Notification Icon
                Center(
                  child: SvgPicture.asset(
                    Assets.icons.svg.icBellOutline.path,
                    width: 20.r,
                    height: 20.r,
                    colorFilter: ColorFilter.mode(
                      context.colors.textPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                // Badge
                if (unreadCount > 0)
                  Positioned(
                    right: 1.r,
                    top: 1.r,
                    child: Container(
                      padding: EdgeInsets.all(3.r),
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? const Color(0xFFFF554C)
                            : const Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDarkMode
                              ? const Color(0xFF1C1C1E)
                              : Colors.white,
                          width: 1.5,
                        ),
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16.r,
                        minHeight: 16.r,
                      ),
                      child: Center(
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: unreadCount > 99 ? 7.sp : 9.sp,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}