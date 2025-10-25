import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../authentication/domain/entities/user.dart';

class ProfileHeader extends StatelessWidget {
  final User user;
  final VoidCallback onEditProfile;

  const ProfileHeader({
    Key? key,
    required this.user,
    required this.onEditProfile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).languageCode; // detect locale

    return InkWell(
      onTap: onEditProfile,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: colors.textSecondary.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.08),
              blurRadius: 8.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Picture
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 36.r,
                  backgroundColor: colors.background,
                  backgroundImage: user.photoUrl != null &&
                      user.photoUrl!.isNotEmpty
                      ? NetworkImage(user.photoUrl!)
                      : null,
                  child: user.photoUrl == null || user.photoUrl!.isEmpty
                      ? Icon(
                    Icons.person,
                    size: 36.sp,
                    color: colors.textSecondary,
                  )
                      : null,
                ),
                // Edit Icon overlay
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.surface,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.edit,
                      size: 12.sp,
                      color: isDark ? Colors.black : Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(width: 16.w),

            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName ?? 'User',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (user.email != null && user.email!.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Text(
                      user.email!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (user.phone != null && user.phone!.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Text(
                      locale.contains('ne')
                          ? NumberFormatUtils.convertToDevanagari(user.phone!)
                          : user.phone!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary.withOpacity(0.8),
                        fontSize: locale.contains('ne')
                            ? 14.sp // ⬆ slightly larger font for Nepali mode
                            : 12.sp,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Arrow icon (same as ProfileMenuItem)
            Icon(
              Icons.chevron_right,
              color: colors.textSecondary,
              size: 24.sp,
            ),
          ],
        ),
      ),
    );
  }
}
