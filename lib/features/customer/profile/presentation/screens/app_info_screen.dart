import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_colors.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../generated/app_localizations.dart';

class AppInfoScreen extends StatefulWidget {
  const AppInfoScreen({super.key});

  @override
  State<AppInfoScreen> createState() => _AppInfoScreenState();
}

class _AppInfoScreenState extends State<AppInfoScreen> {
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() => _packageInfo = info);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: colors.textPrimary, size: 20.sp),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l10n.appInfo,
          style: AppTextStyles.h4.copyWith(color: colors.textPrimary),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 24.h),
            _buildAppHeader(colors, l10n),
            SizedBox(height: 24.h),
            _buildCard(
              colors: colors,
              isDark: isDark,
              child: _buildVersionSection(colors, l10n),
            ),
            SizedBox(height: 16.h),
            _buildCard(
              colors: colors,
              isDark: isDark,
              child: _buildAboutSection(colors, l10n),
            ),
            SizedBox(height: 16.h),
            _buildCard(
              colors: colors,
              isDark: isDark,
              child: _buildDeveloperSection(colors, l10n),
            ),
            SizedBox(height: 16.h),
            _buildCard(
              colors: colors,
              isDark: isDark,
              child: _buildLegalSection(colors, l10n),
            ),
            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }

  // ---------------------
  // Shared Card Wrapper
  // ---------------------
  Widget _buildCard({
    required AppColors colors,
    required bool isDark,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.textSecondary.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.25)
                : Colors.grey.shade300.withOpacity(0.6),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  // ---------------------
  // Header (App Icon + Name)
  // ---------------------
  Widget _buildAppHeader(AppColors colors, AppLocalizations l10n) {
    return Column(
      children: [
        Container(
          width: 100.w,
          height: 100.w,
          decoration: BoxDecoration(
            color: colors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Icon(
            Icons.shopping_bag_rounded,
            size: 48.sp,
            color: colors.primary,
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          _packageInfo?.appName ?? 'Dripmandu',
          style: AppTextStyles.h3.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          l10n.appTagline,
          style: AppTextStyles.bodyMedium.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // ---------------------
  // Version Section
  // ---------------------
  Widget _buildVersionSection(AppColors colors, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(Icons.info_outline, l10n.versionInformation, colors),
        SizedBox(height: 16.h),
        _infoRow(l10n.version, _packageInfo?.version ?? '1.0.0', colors),
        Divider(color: colors.textSecondary.withOpacity(0.1), height: 24.h),
        _infoRow(l10n.buildNumber, _packageInfo?.buildNumber ?? '1', colors),
        Divider(color: colors.textSecondary.withOpacity(0.1), height: 24.h),
        _infoRow(
            l10n.packageName, _packageInfo?.packageName ?? 'com.dripmandu.app', colors),
      ],
    );
  }

  // ---------------------
  // About Section
  // ---------------------
  Widget _buildAboutSection(AppColors colors, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(Icons.shopping_bag_outlined, l10n.aboutApp, colors),
        SizedBox(height: 12.h),
        Text(
          l10n.appDescription,
          style: AppTextStyles.bodyMedium.copyWith(
            color: colors.textSecondary,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  // ---------------------
  // Developer Section
  // ---------------------
  Widget _buildDeveloperSection(AppColors colors, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.code_rounded, color: colors.primary, size: 36.sp),
        SizedBox(height: 12.h),
        Text(
          l10n.developedBy,
          style: AppTextStyles.bodySmall
              .copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
        ),
        SizedBox(height: 4.h),
        Text(
          'Dripmandu Team',
          style: AppTextStyles.h5.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          '© ${DateTime.now().year} Dripmandu. ${l10n.allRightsReserved}',
          style: AppTextStyles.bodySmall.copyWith(
            color: colors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ---------------------
  // Legal Section
  // ---------------------
  Widget _buildLegalSection(AppColors colors, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(Icons.gavel_outlined, l10n.legal, colors),
        SizedBox(height: 30.h),
        _legalItem(
          title: l10n.termsConditions,
          icon: Icons.description_outlined,
          onTap: () => context.push('/profile/terms'),
          colors: colors,
        ),
        Divider(color: colors.textSecondary.withOpacity(0.1), height: 35.h),
        _legalItem(
          title: l10n.privacyPolicy,
          icon: Icons.privacy_tip_outlined,
          onTap: () => context.push('/profile/privacy'),
          colors: colors,
        ),
      ],
    );
  }

  // ---------------------
  // Reusable Widgets
  // ---------------------
  Widget _sectionHeader(IconData icon, String title, AppColors colors) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: colors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(icon, color: colors.primary, size: 22.sp),
        ),
        SizedBox(width: 12.w),
        Text(
          title,
          style: AppTextStyles.h5.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String title, String value, AppColors colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary, fontWeight: FontWeight.w400)),
        Text(value,
            style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _legalItem({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    required AppColors colors,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Row(
        children: [
          Icon(icon, color: colors.primary, size: 22.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.bodyLarge
                  .copyWith(color: colors.textPrimary, fontWeight: FontWeight.w500),
            ),
          ),
          Icon(Icons.chevron_right, color: colors.textSecondary, size: 20.sp),
        ],
      ),
    );
  }
}
