import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../core/localization/cubit/localization_cubit.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../../core/theme/cubit/theme_state.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/settings_entity.dart';
import '../bloc/settings_bloc.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  // Animation controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  // App info
  String _appVersion = '';
  String _buildNumber = '';

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _animationController.forward();

    // Load settings and app version
    _loadSettings();
    _getAppVersion();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _appVersion = packageInfo.version;
        _buildNumber = packageInfo.buildNumber;
      });
    }
  }

  void _loadSettings() {
    context.read<SettingsBloc>().add(LoadSettingsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.surface,
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: Transform.translate(
              offset: Offset(0, _slideAnimation.value),
              child: BlocConsumer<SettingsBloc, SettingsState>(
                listener: (context, state) {
                  if (state is SettingsError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: colors.error,
                        behavior: SnackBarBehavior.floating,
                        margin: EdgeInsets.all(16.r),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                    );
                  } else if (state is SettingsUpdated) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: colors.success,
                        behavior: SnackBarBehavior.floating,
                        margin: EdgeInsets.all(16.r),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is SettingsLoading && state is! SettingsLoaded) {
                    return SingleChildScrollView(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderSection(context, l10n),
                          SizedBox(height: 32.h),
                          _buildShimmerLoading(),
                        ],
                      ),
                    );
                  }

                  if (state is SettingsLoaded) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        _loadSettings();
                        await Future.delayed(const Duration(milliseconds: 1000));
                      },
                      color: colors.primary,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(24.w),
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeaderSection(context, l10n),
                            SizedBox(height: 32.h),
                            _buildSettingsList(context, state.settings),
                            SizedBox(height: 40.h),
                          ],
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderSection(context, l10n),
                        SizedBox(height: 32.h),
                        _buildErrorContent(context, l10n),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds the header section with title and settings icon
  Widget _buildHeaderSection(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : Colors.grey.withAlpha(25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settings,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Manage app preferences and content',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withAlpha(76),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              Icons.settings_rounded,
              color: Colors.white,
              size: 24.sp,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the settings list with all sections
  Widget _buildSettingsList(BuildContext context, SettingsEntity settings) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // App Settings Section
        _buildSectionHeader(context, l10n.appSettings, Icons.tune_rounded),
        SizedBox(height: 16.h),
        _buildLanguageSettings(context),
        SizedBox(height: 16.h),
        _buildThemeSettings(context),
        SizedBox(height: 16.h),
        _buildNotificationSettings(context, settings),

        SizedBox(height: 32.h),

        // Content Management Section
        _buildSectionHeader(
          context,
          l10n.contentManagement,
          Icons.description_rounded,
        ),
        SizedBox(height: 16.h),
        _buildPolicyCard(
          context,
          l10n.privacyPolicy,
          Icons.privacy_tip_rounded,
          'Manage privacy policy content',
              () => context.go('/admin/settings/privacy-policy'),
        ),
        SizedBox(height: 16.h),
        _buildPolicyCard(
          context,
          l10n.termsAndConditions,
          Icons.gavel_rounded,
          'Manage terms and conditions',
              () => context.go('/admin/settings/terms-conditions'),
        ),

        SizedBox(height: 32.h),

        // About App Section
        _buildSectionHeader(context, l10n.aboutApp, Icons.info_rounded),
        SizedBox(height: 16.h),
        _buildAboutCard(context),
      ],
    );
  }

  /// Builds section header with icon
  Widget _buildSectionHeader(
      BuildContext context,
      String title,
      IconData icon,
      ) {
    final colors = context.colors;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: colors.primary.withAlpha(25),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            size: 20.sp,
            color: colors.primary,
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          title,
          style: AppTextStyles.h4.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  /// Builds language settings card
  Widget _buildLanguageSettings(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final localizationCubit = context.read<LocalizationCubit>();
    final currentLocale = Localizations.localeOf(context).languageCode;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : Colors.grey.withAlpha(25),
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        leading: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: colors.primary.withAlpha(25),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            Icons.language_rounded,
            color: colors.primary,
            size: 24.sp,
          ),
        ),
        title: Text(
          l10n.language,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 4.h),
          child: Text(
            _getLanguageName(currentLocale, l10n),
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: colors.primary.withAlpha(25),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButton<String>(
            value: currentLocale,
            underline: const SizedBox(),
            isDense: true,
            icon: Icon(
              Icons.arrow_drop_down_rounded,
              color: colors.primary,
            ),
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            dropdownColor: isDarkMode ? colors.surface : Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            items: [
              DropdownMenuItem(
                value: 'en',
                child: Text(l10n.english),
              ),
              DropdownMenuItem(
                value: 'ne',
                child: Text(l10n.nepali),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                localizationCubit.changeLocale(Locale(value));
              }
            },
          ),
        ),
      ),
    );
  }

  /// Builds theme settings card
  Widget _buildThemeSettings(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final themeCubit = context.read<ThemeCubit>();
    final currentThemeMode = context.watch<ThemeCubit>().state.themeMode;

    String currentTheme;
    switch (currentThemeMode) {
      case ThemeMode.system:
        currentTheme = 'system';
        break;
      case ThemeMode.light:
        currentTheme = 'light';
        break;
      case ThemeMode.dark:
        currentTheme = 'dark';
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : Colors.grey.withAlpha(25),
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        leading: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: colors.primary.withAlpha(25),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            currentThemeMode == ThemeMode.dark
                ? Icons.dark_mode_rounded
                : currentThemeMode == ThemeMode.light
                ? Icons.light_mode_rounded
                : Icons.brightness_auto_rounded,
            color: colors.primary,
            size: 24.sp,
          ),
        ),
        title: Text(
          l10n.theme,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 4.h),
          child: Text(
            _getThemeName(currentTheme, l10n),
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: colors.primary.withAlpha(25),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButton<String>(
            value: currentTheme,
            underline: const SizedBox(),
            isDense: true,
            icon: Icon(
              Icons.arrow_drop_down_rounded,
              color: colors.primary,
            ),
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            dropdownColor: isDarkMode ? colors.surface : Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            items: [
              DropdownMenuItem(
                value: 'system',
                child: Row(
                  children: [
                    Icon(
                      Icons.brightness_auto_rounded,
                      size: 18.sp,
                      color: colors.textPrimary,
                    ),
                    SizedBox(width: 8.w),
                    Text(l10n.systemDefault),
                  ],
                ),
              ),
              DropdownMenuItem(
                value: 'light',
                child: Row(
                  children: [
                    Icon(
                      Icons.light_mode_rounded,
                      size: 18.sp,
                      color: colors.textPrimary,
                    ),
                    SizedBox(width: 8.w),
                    Text(l10n.lightTheme),
                  ],
                ),
              ),
              DropdownMenuItem(
                value: 'dark',
                child: Row(
                  children: [
                    Icon(
                      Icons.dark_mode_rounded,
                      size: 18.sp,
                      color: colors.textPrimary,
                    ),
                    SizedBox(width: 8.w),
                    Text(l10n.darkTheme),
                  ],
                ),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                ThemeType themeType;
                switch (value) {
                  case 'light':
                    themeType = ThemeType.light;
                    break;
                  case 'dark':
                    themeType = ThemeType.dark;
                    break;
                  default:
                    themeType = ThemeType.system;
                    break;
                }
                themeCubit.changeTheme(themeType);

                // Save the setting
                final settings = SettingsEntity(theme: value);
                context.read<SettingsBloc>().add(UpdateSettingsEvent(settings));
              }
            },
          ),
        ),
      ),
    );
  }

  /// Builds notification settings card
  Widget _buildNotificationSettings(
      BuildContext context,
      SettingsEntity settings,
      ) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : Colors.grey.withAlpha(25),
          width: 1,
        ),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        secondary: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: colors.primary.withAlpha(25),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            settings.notificationsEnabled
                ? Icons.notifications_active_rounded
                : Icons.notifications_off_rounded,
            color: colors.primary,
            size: 24.sp,
          ),
        ),
        title: Text(
          l10n.notifications,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 4.h),
          child: Text(
            l10n.enableDisableNotifications,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        value: settings.notificationsEnabled,
        activeColor: colors.primary,
        onChanged: (value) {
          final newSettings = settings.copyWith(notificationsEnabled: value);
          context.read<SettingsBloc>().add(UpdateSettingsEvent(newSettings));
        },
      ),
    );
  }

  /// Builds policy/content management card
  Widget _buildPolicyCard(
      BuildContext context,
      String title,
      IconData icon,
      String subtitle,
      VoidCallback onTap,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : Colors.grey.withAlpha(25),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: colors.primary.withAlpha(25),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    icon,
                    color: colors.primary,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 18.sp,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds about app card
  Widget _buildAboutCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDarkMode
              ? [
            colors.primary.withAlpha(25),
            colors.primary.withAlpha(12),
          ]
              : [
            colors.primary.withAlpha(38),
            colors.primary.withAlpha(25),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: colors.primary.withAlpha(76),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 70.w,
                height: 70.w,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withAlpha(102),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.shopping_cart_rounded,
                    size: 36.sp,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 20.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QuickCart Admin',
                      style: AppTextStyles.h4.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Version $_appVersion (Build $_buildNumber)',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Container(
            height: 1,
            color: isDarkMode
                ? Colors.white.withAlpha(25)
                : Colors.black.withAlpha(25),
          ),
          SizedBox(height: 20.h),
          Text(
            l10n.aboutAppDescription,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textPrimary,
              height: 1.6,
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Icon(
                Icons.copyright_rounded,
                size: 16.sp,
                color: colors.textSecondary,
              ),
              SizedBox(width: 8.w),
              Text(
                '2024 QuickCart. All rights reserved.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds error content when settings fail to load
  Widget _buildErrorContent(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: isDarkMode ? colors.surface : colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : Colors.grey.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 80.sp,
              color: colors.error,
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.failedToLoadSettings,
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'Unable to load settings. Please try again.',
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: _loadSettings,
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: Text(l10n.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds shimmer loading effect
  Widget _buildShimmerLoading() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDarkMode ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDarkMode ? Colors.grey[700]! : Colors.grey[100]!;
    final colors = context.colors;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App Settings Section
          _buildShimmerSectionHeader(),
          SizedBox(height: 16.h),
          _buildShimmerCard(height: 88.h),
          SizedBox(height: 16.h),
          _buildShimmerCard(height: 88.h),
          SizedBox(height: 16.h),
          _buildShimmerCard(height: 88.h),
          SizedBox(height: 32.h),

          // Content Management Section
          _buildShimmerSectionHeader(),
          SizedBox(height: 16.h),
          _buildShimmerCard(height: 80.h),
          SizedBox(height: 16.h),
          _buildShimmerCard(height: 80.h),
          SizedBox(height: 32.h),

          // About Section
          _buildShimmerSectionHeader(),
          SizedBox(height: 16.h),
          _buildShimmerCard(height: 200.h),
        ],
      ),
    );
  }

  Widget _buildShimmerSectionHeader() {
    return Row(
      children: [
        Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        SizedBox(width: 12.w),
        Container(
          width: 150.w,
          height: 24.h,
          color: Colors.white,
        ),
      ],
    );
  }

  Widget _buildShimmerCard({required double height}) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : Colors.grey.withAlpha(25),
          width: 1,
        ),
      ),
    );
  }

  String _getLanguageName(String code, AppLocalizations l10n) {
    switch (code) {
      case 'en':
        return l10n.english;
      case 'ne':
        return l10n.nepali;
      default:
        return l10n.english;
    }
  }

  String _getThemeName(String theme, AppLocalizations l10n) {
    switch (theme) {
      case 'system':
        return l10n.systemDefault;
      case 'light':
        return l10n.lightTheme;
      case 'dark':
        return l10n.darkTheme;
      default:
        return l10n.systemDefault;
    }
  }
}