import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_cart/features/admin/authentication/presentation/bloc/auth_event.dart';
import 'package:quick_cart/features/admin/authentication/presentation/bloc/auth_state.dart';
import '../../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../../core/theme/cubit/theme_state.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../shared/presentation/widgets/animation_particles.dart';
import '../bloc/auth_bloc.dart';

/// Splash screen displayed during app initialization.
///
/// This screen handles:
/// - Initial authentication state verification
/// - Animated logo and UI elements presentation
/// - Minimum display duration enforcement
/// - Automatic navigation based on authentication status
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  /// Main animation controller for orchestrating all splash screen animations
  late AnimationController _mainController;

  /// Animation for fade-in effect of splash screen elements
  late Animation<double> _fadeAnimation;

  /// Animation for scaling effect of splash screen elements
  late Animation<double> _scaleAnimation;

  /// Flag to track whether the minimum splash screen display duration has elapsed
  bool _delayComplete = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller with 3-second duration
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    // Configure fade animation to complete within first 30% of total animation duration
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    // Configure scale animation to complete within first 60% of total animation duration
    // Uses elastic curve for a bounce effect
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    // Start the animation sequence
    _mainController.forward();

    // Trigger authentication status check after initial build
    Future.microtask(() {
      if (!mounted) return;
      context.read<AuthBloc>().add(CheckAuthStatusEvent());
    });

    // Initialize minimum display duration timer
    _setMinimumDelay();
  }

  /// Enforces a minimum 4-second display duration for the splash screen.
  ///
  /// This ensures users see the branding and animations even if
  /// authentication check completes quickly.
  Future<void> _setMinimumDelay() async {
    await Future.delayed(const Duration(seconds: 4));
    if (mounted) {
      setState(() {
        _delayComplete = true;
      });
      // Check if we need to navigate after delay completes
      _checkCurrentAuthState();
    }
  }

  /// Checks current authentication state and navigates accordingly.
  ///
  /// Only executes after minimum delay has completed to prevent
  /// premature navigation.
  void _checkCurrentAuthState() {
    if (!_delayComplete) return;

    final currentState = context.read<AuthBloc>().state;

    if (currentState.status == AuthStatus.authenticated) {
      // Navigate to dashboard if user is authenticated
      context.go('/admin/dashboard');
    } else if (currentState.status == AuthStatus.unauthenticated) {
      // Navigate to login if user is not authenticated
      context.go('/admin/login');
    }
  }

  @override
  void dispose() {
    // Clean up animation controller to prevent memory leaks
    _mainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;

    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState.isDarkMode;

        return BlocListener<AuthBloc, AuthState>(
          // Listen for authentication state changes and navigate accordingly
          listener: (context, state) {
            // Only navigate if minimum delay has completed
            if (!_delayComplete) return;

            if (state.status == AuthStatus.authenticated) {
              // Navigate to dashboard for authenticated users
              context.go('/admin/dashboard');
            } else if (state.status == AuthStatus.unauthenticated) {
              // Navigate to login for unauthenticated users
              context.go('/admin/login');
            }
          },
          child: Scaffold(
            body: Container(
              // Apply theme-aware gradient background
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDarkMode
                      ? [const Color(0xFF0F0F1E), const Color(0xFF1A1A2E)]
                      : [const Color(0xFFF5F7FA), const Color(0xFFE9ECEF)],
                ),
              ),
              child: Stack(
                children: [
                  // Background animated particles for visual effect
                  AnimationParticles(
                    particleCount: 50,
                    starCount: 30,
                    isDarkMode: isDarkMode,
                    particleSpeed: 0.001,
                    maxParticleSize: 3.0,
                  ),

                  // Main splash screen content
                  SafeArea(
                    child: AnimatedBuilder(
                      animation: _mainController,
                      builder: (context, child) {
                        return FadeTransition(
                          opacity: _fadeAnimation,
                          child: Transform.scale(
                            scale: _scaleAnimation.value,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Application logo with gradient background
                                  _buildStaticLogo(isDarkMode),

                                  SizedBox(height: 60.h),

                                  // Application title and subtitle
                                  _buildAppTitle(isDarkMode, appLocalizations),

                                  SizedBox(height: 80.h),

                                  // Loading progress indicator
                                  _buildCircularProgress(isDarkMode),

                                  SizedBox(height: 100.h),

                                  // Copyright footer
                                  _buildMinimalFooter(
                                    isDarkMode,
                                    appLocalizations,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds the application logo with radial gradient background effect.
  ///
  /// Creates a multi-layered circular design with:
  /// - Outer radial gradient for glow effect
  /// - Inner circular gradient container
  /// - Logo image at center
  Widget _buildStaticLogo(bool isDarkMode) {
    return Container(
      width: 200.r,
      height: 200.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Outer glow effect using radial gradient
        gradient: RadialGradient(
          colors: [
            context.colors.primary.withOpacity(0.3),
            context.colors.primary.withOpacity(0.1),
            Colors.transparent,
          ],
          stops: const [0.3, 0.7, 1.0],
        ),
      ),
      child: Center(
        child: Container(
          width: 140.r,
          height: 140.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // Inner gradient for logo background
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colors.primary,
                context.colors.primary.withOpacity(0.7),
              ],
            ),
            // Shadow effect for depth
            boxShadow: [
              BoxShadow(
                color: context.colors.primary.withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Center(
            // Display logo image
            child: Image.asset(
              Assets.icons.png.logo.path,
              width: 70.r,
              height: 70.r,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the application title section.
  ///
  /// Displays:
  /// - Main app name
  /// - Decorative divider line
  /// - Subtitle (Admin Dashboard)
  Widget _buildAppTitle(bool isDarkMode, AppLocalizations l10n) {
    return Column(
      children: [
        // Main application name
        Text(
          l10n.appName,
          style: TextStyle(
            fontFamily: 'Lato',
            fontSize: 42.sp,
            fontWeight: FontWeight.w300,
            color: context.colors.textPrimary,
            letterSpacing: 3.w,
          ),
        ),

        SizedBox(height: 8.h),

        // Decorative divider line
        Container(
          width: 120.w,
          height: 1,
          color: context.colors.textPrimary.withOpacity(0.3),
        ),

        SizedBox(height: 8.h),

        // Subtitle text
        Text(
          l10n.adminDashboard,
          style: TextStyle(
            fontFamily: 'Lato',
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: context.colors.textSecondary,
            letterSpacing: 1.w,
          ),
        ),
      ],
    );
  }

  /// Builds an animated circular progress indicator.
  ///
  /// Shows loading progress with:
  /// - Background circle outline
  /// - Animated progress arc
  /// - Percentage text at center
  Widget _buildCircularProgress(bool isDarkMode) {
    return AnimatedBuilder(
      animation: _mainController,
      builder: (context, child) {
        return SizedBox(
          width: 100.r,
          height: 100.r,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background circle outline
              Container(
                width: 100.r,
                height: 100.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.colors.primary.withOpacity(0.1),
                    width: 3,
                  ),
                ),
              ),

              // Animated progress arc
              CustomPaint(
                size: Size(100.r, 100.r),
                painter: ArcPainter(
                  progress: _mainController.value,
                  color: context.colors.primary,
                  strokeWidth: 3,
                ),
              ),

              // Progress percentage text
              Text(
                '${(_mainController.value * 100).toInt()}%',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds the footer section with copyright information.
  ///
  /// Displays copyright text with current year dynamically.
  Widget _buildMinimalFooter(bool isDarkMode, AppLocalizations l10n) {
    return Text(
      '${l10n.copyright} • ${DateTime.now().year}',
      style: TextStyle(
        fontFamily: 'Lato',
        fontSize: 12.sp,
        fontWeight: FontWeight.w300,
        color: context.colors.textSecondary.withOpacity(0.6),
        letterSpacing: 0.5.w,
      ),
    );
  }
}

/// Custom painter for drawing animated circular progress arc.
///
/// Draws a circular arc that fills based on the progress value (0.0 to 1.0).
class ArcPainter extends CustomPainter {
  /// Current progress value (0.0 to 1.0)
  final double progress;

  /// Color of the progress arc
  final Color color;

  /// Width of the arc stroke
  final double strokeWidth;

  ArcPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Configure paint properties for the arc
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round; // Rounded ends for smoother appearance

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Draw arc starting from top (-π/2) and sweeping based on progress
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start angle (top of circle)
      2 * math.pi * progress, // Sweep angle based on progress
      false, // Use center (false for arc, true for pie)
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant ArcPainter oldDelegate) {
    // Repaint only when progress value changes
    return oldDelegate.progress != progress;
  }
}
