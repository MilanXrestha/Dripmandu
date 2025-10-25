import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../notification/presentation/widgets/notification_badge.dart';
import 'home_shimmer.dart';

class HomeAppBar extends StatelessWidget {
  final UserModel? userProfile;
  final bool isLoading;

  const HomeAppBar({
    super.key,
    required this.userProfile,
    this.isLoading = false,
  });

  String _getGreeting(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hour = DateTime.now().hour;

    if (hour < 12) return l10n.goodMorning;
    if (hour < 17) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

  String _getFirstName(String? fullName) {
    if (fullName == null || fullName.isEmpty) return '';
    return fullName.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDarkMode
          ? SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      )
          : SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: MediaQuery.of(context).padding.top + 8.h,
          bottom: 12.h,
        ),
        color: theme.scaffoldBackgroundColor,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ========================================
            // USER PROFILE PHOTO
            // ========================================
            isLoading
                ? ShimmerCircle(size: 46.r)
                : GestureDetector(
              onTap: () {
                context.push('/profile');
              },
              child: Hero(
                tag: 'profile_picture',
                child: Container(
                  width: 46.r,
                  height: 46.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.04),
                    border: Border.all(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.12)
                          : Colors.black.withOpacity(0.08),
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(46.r),
                    child: userProfile?.photoUrl?.isNotEmpty == true
                        ? CachedNetworkImage(
                      imageUrl: userProfile!.photoUrl!,
                      fit: BoxFit.cover,
                      fadeInDuration: const Duration(milliseconds: 150),
                      errorWidget: (context, url, error) => Icon(
                        Icons.person,
                        size: 24.r,
                        color: context.colors.primary,
                      ),
                    )
                        : Icon(
                      Icons.person,
                      size: 24.r,
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(width: 12.w),

            // ========================================
            // USER NAME & GREETING
            // ========================================
            Expanded(
              child: isLoading
                  ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShimmerBox(height: 18.h, width: 150.w),
                  SizedBox(height: 5.h),
                  ShimmerBox(height: 13.h, width: 100.w),
                ],
              )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // USERNAME ON TOP
                  Text(
                    userProfile != null
                        ? '${l10n.hi}, ${_getFirstName(userProfile!.fullName)}!'
                        : l10n.welcome,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                      fontSize: 17.sp,
                      letterSpacing: -0.3,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  // GREETING BELOW
                  Text(
                    _getGreeting(context),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),

            // ========================================
            // SEARCH ICON
            // ========================================
            GestureDetector(
              onTap: () {
                context.push('/search');
              },
              child: Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.black.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.06),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    Assets.icons.svg.icSearch.path,
                    width: 20.r,
                    height: 20.r,
                    colorFilter: ColorFilter.mode(
                      context.colors.textPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(width: 8.w),

            // ========================================
            // NOTIFICATION BADGE
            // ========================================
            NotificationBadge(
              onTap: () {
                context.push('/profile/notifications');
              },
            ),
          ],
        ),
      ),
    );
  }
}