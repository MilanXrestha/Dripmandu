import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_event.dart';
import '../../../main/presentation/bloc/customer_data_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeInAnimation;
  String _appVersion = '';
  bool _isDataLoaded = false;
  bool _isAnimationComplete = false;

  @override
  void initState() {
    super.initState();

    // Set up animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward().then((_) {
      setState(() {
        _isAnimationComplete = true;
      });
      _navigateIfReady();
    });

    // Load app version
    _loadAppVersion();

    // Start preloading data
    _preloadData();
  }

  Future<void> _loadAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _appVersion = packageInfo.version;
      });
    }
  }


  Future<void> _preloadData() async {
    // Initialize the CustomerDataBloc
    final customerDataBloc = di.sl<CustomerDataBloc>();

    // Start loading data
    customerDataBloc.add(const InitializeCustomerDataEvent());

    // Listen for data loading completion
    final subscription = customerDataBloc.stream.listen((state) {
      // Consider data loaded if we have any categories and banners
      if (state.status == CustomerDataStatus.loaded &&
          (state.banners.isNotEmpty || state.categories.isNotEmpty)) {
        if (mounted) {
          setState(() {
            _isDataLoaded = true;
          });
          _navigateIfReady();
        }
      } else if (state.status == CustomerDataStatus.error) {
        // Even with error, we can still proceed after a minimum time
        // The error handling will be done in the home screen
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _isDataLoaded = true;
            });
            _navigateIfReady();
          }
        });
      }
    });

    // Failsafe: consider data loaded after 4 seconds even if we didn't get a completion signal
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && !_isDataLoaded) {
        setState(() {
          _isDataLoaded = true;
        });
        _navigateIfReady();
        subscription.cancel();
      }
    });
  }

  void _navigateIfReady() async {
    // Only navigate if both animation is complete and data is loaded (or timeout reached)
    if (_isAnimationComplete && _isDataLoaded) {
      final prefs = await SharedPreferences.getInstance();
      final hasCompletedOnboarding = prefs.getBool('onboarding_complete') ?? false;

      // Check if user is already logged in
      final authToken = prefs.getString('customer_token');
      final userExists = prefs.getString('customer_user');
      final isLoggedIn = authToken != null && userExists != null;

      if (!hasCompletedOnboarding) {
        context.go('/onboarding');
      } else if (isLoggedIn) {
        // If already logged in, go directly to main screen
        context.go('/main');
      } else {
        // Only go to login if not logged in
        context.go('/login');
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      // Set background to transparent so the Container gradient shows through
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: isDarkMode ? null : context.colors.background, // plain color for light mode
          gradient: isDarkMode
              ? context.colors.backgroundGradient  // gradient only in dark mode
              : null,
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeInAnimation,
              child: Column(
                children: [
                  const Spacer(),
                  // App Logo with PNG image
                  Container(
                    width: 100.w,
                    height: 100.w,
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.1) // Glassmorphic effect
                          : Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.1)
                            : Colors.white.withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),

                    child: Center(
                      child: Image.asset(
                        Assets.icons.png.appIcon.path,
                        width: 60.w,
                        height: 60.w,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  SizedBox(height: 30.h),

                  // App Title
                  Text(
                    l10n.appName,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                    ),
                  ),

                  SizedBox(height: 8.h),

                  // App Subtitle
                  Text(
                    l10n.splashSubtitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),

                  SizedBox(height: 8.h),

                  // App Version
                  Text(
                    'v$_appVersion',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),

                  SizedBox(height: 30.h),

                  // Loading indicator
                  SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        context.colors.primary,
                      ),
                      strokeWidth: 3.w,
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Loading status text
                  // Text(
                  //   _isDataLoaded
                  //       ? l10n.loading
                  //       : l10n.loading,
                  //   style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  //     color: context.colors.textSecondary,
                  //   ),
                  // ),

                  const Spacer(), // keeps footer at the bottom
                  // Copyright
                  Padding(
                    padding: EdgeInsets.only(bottom: 20.h),
                    child: Column(
                      children: [
                        Text(
                          l10n.copyright,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          l10n.allRightsReserved,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}