import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../core/localization/cubit/localization_cubit.dart';
import '../../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../../core/theme/cubit/theme_state.dart';
import '../../../../../core/resources/app_colors.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import 'admin_drawer.dart';

// Static variable to maintain drawer state across navigation
class DrawerState {
  static final ValueNotifier<bool> isExpanded = ValueNotifier<bool>(true);
}

class AdminScaffold extends StatefulWidget {
  final Widget body;
  final String title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final String currentPath;

  const AdminScaffold({
    Key? key,
    required this.body,
    required this.title,
    this.actions,
    this.floatingActionButton,
    required this.currentPath,
  }) : super(key: key);

  @override
  State<AdminScaffold> createState() => _AdminScaffoldState();
}

class _AdminScaffoldState extends State<AdminScaffold>
    with AutomaticKeepAliveClientMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final l10n = AppLocalizations.of(context)!;

    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        final bool isDesktop = sizingInformation.isDesktop;

        return RepaintBoundary(
          // Prevent unnecessary repaints
          child: Scaffold(
            key: _scaffoldKey,
            appBar: _buildAppBar(context, l10n, isDesktop),
            drawer: isDesktop
                ? null
                : AdminDrawer(
                    isExpanded: true,
                    currentRoutePath: widget.currentPath,
                  ),
            body: Row(
              children: [
                if (isDesktop)
                  ValueListenableBuilder<bool>(
                    valueListenable: DrawerState.isExpanded,
                    builder: (context, isExpanded, child) {
                      return AdminDrawer(
                        key: const ValueKey('desktop_drawer'), // Stable key
                        isExpanded: isExpanded,
                        currentRoutePath: widget.currentPath,
                        onToggle: () {
                          DrawerState.isExpanded.value =
                              !DrawerState.isExpanded.value;
                        },
                      );
                    },
                  ),
                Expanded(
                  child: RepaintBoundary(
                    // Prevent body repaints when drawer changes
                    child: widget.body,
                  ),
                ),
              ],
            ),
            floatingActionButton: widget.floatingActionButton,
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
    bool isDesktop,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDarkMode
        ? context.colors.primary
        : context.colors.primary;

    return PreferredSize(
      preferredSize: Size.fromHeight(65.h), // Reduced height
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDarkMode
                      ? [
                          const Color(0xFF1E1B3C).withOpacity(0.9),
                          const Color(0xFF2D2A54).withOpacity(0.8),
                        ]
                      : [
                          Colors.white.withOpacity(0.95),
                          Colors.white.withOpacity(0.85),
                        ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: isDarkMode
                        ? primaryColor.withOpacity(0.2)
                        : Colors.black.withOpacity(0.08),
                    width: 1.5,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDarkMode
                        ? Colors.black.withOpacity(0.3)
                        : Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                  if (isDarkMode)
                    BoxShadow(
                      color: primaryColor.withOpacity(0.1),
                      blurRadius: 30,
                      offset: const Offset(0, 0),
                    ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(isDarkMode ? 0.1 : 0.8),
                      Colors.white.withOpacity(isDarkMode ? 0.05 : 0.6),
                    ],
                  ),
                ),
              ),
            ),
            leading: isDesktop
                ? ValueListenableBuilder<bool>(
                    valueListenable: DrawerState.isExpanded,
                    builder: (context, isExpanded, child) {
                      return Tooltip(
                        message: isExpanded ? 'Collapse menu' : 'Expand menu',
                        child: Container(
                          margin: EdgeInsets.all(6.w), // Reduced margin
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                primaryColor.withOpacity(0.2),
                                primaryColor.withOpacity(0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10.r),
                            // Reduced radius
                            border: Border.all(
                              color: primaryColor.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(10.r),
                            child: InkWell(
                              onTap: () {
                                DrawerState.isExpanded.value =
                                    !DrawerState.isExpanded.value;
                              },
                              borderRadius: BorderRadius.circular(10.r),
                              child: Center(
                                child: AnimatedRotation(
                                  turns: isExpanded ? 0.5 : 0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    isExpanded
                                        ? Icons.menu_open_rounded
                                        : Icons.menu_rounded,
                                    color: isDarkMode
                                        ? Colors.white
                                        : Colors.black,
                                    size: 20.sp, // Reduced size
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : Container(
                    margin: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          primaryColor.withOpacity(0.2),
                          primaryColor.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: primaryColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10.r),
                      child: InkWell(
                        onTap: () => _scaffoldKey.currentState?.openDrawer(),
                        borderRadius: BorderRadius.circular(10.r),
                        child: Center(
                          child: Icon(
                            Icons.menu_rounded,
                            color: isDarkMode ? Colors.white : Colors.black,
                            size: 20.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
            title: Text(
              widget.title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isDarkMode ? Colors.white : Colors.black,
                fontSize: 20.sp, // Reduced font size
                letterSpacing: 0.3.w,
              ),
            ),
            actions: [
              if (widget.actions != null) ...widget.actions!,
              _buildThemeToggle(context, l10n, isDarkMode),
              _buildLanguageToggle(context, l10n, isDarkMode),
              SizedBox(width: 12.w), // Reduced spacing
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeToggle(
    BuildContext context,
    AppLocalizations l10n,
    bool isDarkMode,
  ) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 3.w), // Reduced margin
          decoration: BoxDecoration(
            color: isDarkMode
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10.r), // Reduced radius
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.2)
                  : Colors.black.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: IconButton(
            padding: EdgeInsets.all(8.w), // Reduced padding
            icon: Icon(
              state.themeType == ThemeType.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              color: isDarkMode ? Colors.white : Colors.black,
              size: 18.sp, // Reduced size
            ),
            tooltip: state.themeType == ThemeType.dark
                ? (l10n.switchToLightMode ?? 'Switch to light mode')
                : (l10n.switchToDarkMode ?? 'Switch to dark mode'),
            onPressed: () {
              final nextTheme = state.themeType == ThemeType.dark
                  ? ThemeType.light
                  : ThemeType.dark;
              context.read<ThemeCubit>().changeTheme(nextTheme);
            },
          ),
        );
      },
    );
  }

  Widget _buildLanguageToggle(
    BuildContext context,
    AppLocalizations l10n,
    bool isDarkMode,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 3.w),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withOpacity(0.1)
            : Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withOpacity(0.2)
              : Colors.black.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: PopupMenuButton<Locale>(
        padding: EdgeInsets.all(8.w),
        tooltip: l10n.changeLanguage ?? 'Change language',
        icon: Icon(
          Icons.language_rounded,
          color: isDarkMode ? Colors.white : Colors.black,
          size: 18.sp,
        ),
        offset: Offset(0, 45.h),
        // Reduced offset
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        // Reduced radius
        color: Colors.transparent,
        elevation: 0,
        onSelected: (Locale locale) {
          context.read<LocalizationCubit>().changeLocale(locale);
        },
        itemBuilder: (BuildContext context) {
          return [
            PopupMenuItem<Locale>(
              value: const Locale('en'),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 3.h,
                    ), // Reduced padding
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDarkMode
                            ? [
                                const Color(0xFF1E1B3C).withOpacity(0.9),
                                const Color(0xFF2D2A54).withOpacity(0.8),
                              ]
                            : [
                                Colors.white.withOpacity(0.95),
                                Colors.white.withOpacity(0.8),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color:
                            (isDarkMode
                                    ? context.colors.primary
                                    : context.colors.primary)
                                .withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text('🇺🇸'),
                        SizedBox(width: 10.w), // Reduced spacing
                        Text(
                          l10n.english ?? 'English',
                          style: TextStyle(
                            color: isDarkMode ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w500,
                            fontSize: 13.sp, // Reduced font size
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            PopupMenuItem<Locale>(
              value: const Locale('ne'),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDarkMode
                            ? [
                                const Color(0xFF1E1B3C).withOpacity(0.9),
                                const Color(0xFF2D2A54).withOpacity(0.8),
                              ]
                            : [
                                Colors.white.withOpacity(0.95),
                                Colors.white.withOpacity(0.8),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color:
                            (isDarkMode
                                    ? context.colors.primary
                                    : context.colors.primary)
                                .withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text('🇳🇵'),
                        SizedBox(width: 10.w),
                        Text(
                          l10n.nepali ?? 'नेपाली',
                          style: TextStyle(
                            color: isDarkMode ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w500,
                            fontSize: 13.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
      ),
    );
  }
}
