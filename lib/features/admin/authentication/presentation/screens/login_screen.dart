import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_cart/features/admin/authentication/presentation/bloc/auth_event.dart'
    show LoginEvent;
import 'package:quick_cart/features/admin/authentication/presentation/bloc/auth_state.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../../../core/localization/cubit/localization_cubit.dart';
import '../../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../../core/theme/cubit/theme_state.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../shared/presentation/widgets/animation_particles.dart';
import '../bloc/auth_bloc.dart';

/// Admin login screen with glassmorphic design and animated particles background.
///
/// Features:
/// - Responsive layout (desktop and mobile)
/// - Theme toggle (dark/light mode)
/// - Language toggle (English/Nepali)
/// - Form validation with real-time error feedback
/// - Glassmorphic UI with backdrop blur effects
/// - Animated entrance with fade, slide, and scale transitions
/// - Remember me functionality
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  /// Form key for validation
  final _formKey = GlobalKey<FormState>();

  /// Animation controller for entrance animations
  late AnimationController _animationController;

  /// Fade animation for opacity transition
  late Animation<double> _fadeAnimation;

  /// Slide animation for vertical position transition
  late Animation<double> _slideAnimation;

  /// Scale animation for size transition
  late Animation<double> _scaleAnimation;

  /// Focus node for email input field
  final FocusNode _emailFocusNode = FocusNode();

  /// Focus node for password input field
  final FocusNode _passwordFocusNode = FocusNode();

  /// Email validation error message
  String? _emailError;

  /// Password validation error message
  String? _passwordError;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller with 1.5 second duration
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Configure fade animation (0% to 50% of total duration)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    // Configure slide animation (0% to 60% of total duration)
    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    // Configure scale animation (0% to 60% of total duration)
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    // Start entrance animations
    _animationController.forward();

    // Clear email error when user focuses on email field
    _emailFocusNode.addListener(() {
      if (_emailFocusNode.hasFocus && _emailError != null) {
        setState(() {
          _emailError = null;
        });
      }
    });

    // Clear password error when user focuses on password field
    _passwordFocusNode.addListener(() {
      if (_passwordFocusNode.hasFocus && _passwordError != null) {
        setState(() {
          _passwordError = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Navigate to dashboard on successful authentication
        if (state.status == AuthStatus.authenticated && state.user != null) {
          context.go('/admin/dashboard');
        }
        // Show error message on authentication failure
        else if (state.status == AuthStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _getUserFriendlyErrorMessage(
                  state.errorMessage,
                  appLocalizations,
                ),
              ),
              backgroundColor: context.colors.error,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.r),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          );
        }
      },
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          final isDarkMode = themeState.isDarkMode;

          return Scaffold(
            body: Container(
              // Gradient background based on theme
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDarkMode
                      ? [
                          const Color(0xFF0A0E27),
                          const Color(0xFF1C1E33),
                          const Color(0xFF0F1331),
                        ]
                      : [
                          const Color(0xFFF0F4F8),
                          const Color(0xFFE2E8F0),
                          const Color(0xFFCBD5E1),
                        ],
                ),
              ),
              child: Stack(
                children: [
                  // Animated particles background layer
                  AnimationParticles(
                    particleCount: 60,
                    starCount: 30,
                    isDarkMode: isDarkMode,
                    particleSpeed: 0.0005,
                    maxParticleSize: 3.0,
                  ),

                  // Top bar with theme and language toggle controls
                  _buildTopBar(isDarkMode),

                  // Main content with entrance animations
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: Transform.translate(
                          offset: Offset(0, _slideAnimation.value),
                          child: Transform.scale(
                            scale: _scaleAnimation.value,
                            child: ResponsiveBuilder(
                              builder: (context, sizingInformation) {
                                // Show desktop layout for larger screens
                                if (sizingInformation.isDesktop) {
                                  return _buildDesktopLayout(isDarkMode);
                                }
                                // Show mobile layout for smaller screens
                                else {
                                  return _buildMobileLayout(isDarkMode);
                                }
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Converts technical error messages to user-friendly messages.
  ///
  /// Maps common error patterns to localized user-friendly messages.
  /// Falls back to generic invalid credentials message for unknown errors.
  String _getUserFriendlyErrorMessage(
    String? errorMessage,
    AppLocalizations? appLocalizations,
  ) {
    if (errorMessage == null)
      return appLocalizations?.errorOccurred ?? 'Something went wrong';

    final lowerError = errorMessage.toLowerCase();

    // Email or user not found errors
    if (lowerError.contains('email') ||
        lowerError.contains('user') ||
        lowerError.contains('not found')) {
      return appLocalizations?.invalidCredentials ??
          'Invalid email or password';
    }

    // Incorrect password errors
    if (lowerError.contains('password') || lowerError.contains('incorrect')) {
      return appLocalizations?.invalidCredentials ??
          'Invalid email or password';
    }

    // Network connectivity errors
    if (lowerError.contains('network') || lowerError.contains('connection')) {
      return appLocalizations?.networkError ??
          'Please check your internet connection';
    }

    // Server errors
    if (lowerError.contains('server') || lowerError.contains('500')) {
      return appLocalizations?.serverError ??
          'Server is temporarily unavailable';
    }

    // Default fallback message
    return appLocalizations?.invalidCredentials ?? 'Invalid email or password';
  }

  /// Builds the top bar containing theme and language toggle buttons.
  Widget _buildTopBar(bool isDarkMode) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Container(
          height: 70.h,
          padding: EdgeInsets.only(right: 80.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildThemeToggle(isDarkMode),
              SizedBox(width: 12.w),
              _buildLanguageToggle(isDarkMode),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the desktop layout with split view.
  ///
  /// Left side (60%): Brand information, welcome message, and features
  /// Right side (40%): Login form
  Widget _buildDesktopLayout(bool isDarkMode) {
    return Padding(
      padding: EdgeInsets.only(top: 40.h),
      child: Row(
        children: [
          // Left side - Brand & Info section
          Expanded(
            flex: 7,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 48.w),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Application logo
                    _buildStaticLogo(isDarkMode, 120.r),

                    SizedBox(height: 24.h),

                    // Application name
                    Text(
                      AppLocalizations.of(context)?.appName ?? 'DRIPMANDU',
                      style: TextStyle(
                        fontSize: 36.sp,
                        fontWeight: FontWeight.w300,
                        color: context.colors.textPrimary,
                        letterSpacing: 3.w,
                      ),
                    ),

                    SizedBox(height: 40.h),

                    // Welcome message
                    Text(
                      AppLocalizations.of(context)?.welcomeBack ??
                          'Welcome Back!',
                      style: TextStyle(
                        fontSize: 42.sp,
                        fontWeight: FontWeight.w700,
                        color: context.colors.textPrimary,
                        shadows: [
                          Shadow(
                            color: context.colors.textPrimary.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Dashboard subtitle
                    Text(
                      AppLocalizations.of(context)?.adminDashboard ??
                          'Admin Dashboard',
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w400,
                        color: context.colors.textSecondary,
                      ),
                    ),

                    SizedBox(height: 32.h),

                    // Description text
                    SizedBox(
                      width: 500.w,
                      child: Text(
                        AppLocalizations.of(context)?.splashSubtitle ??
                            'Manage your business with powerful tools and insights.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.sp,
                          height: 1.6,
                          color: context.colors.textSecondary.withOpacity(0.8),
                        ),
                      ),
                    ),

                    SizedBox(height: 48.h),

                    // Feature highlights
                    _buildFeatures(isDarkMode),
                  ],
                ),
              ),
            ),
          ),

          // Right side - Login form section
          Expanded(
            flex: 5,
            child: Center(
              child: Container(
                width: 420.w,
                margin: EdgeInsets.only(
                  top: 20.h,
                  bottom: 40.h,
                  left: 40.w,
                  right: 40.w,
                ),
                child: _buildGlassLoginCard(isDarkMode),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the mobile layout with vertical scrolling.
  ///
  /// Displays all content in a single column:
  /// Logo -> App name -> Welcome message -> Login form
  Widget _buildMobileLayout(bool isDarkMode) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(top: 80.h),
          child: Column(
            children: [
              SizedBox(height: 40.h),

              // Application logo
              _buildStaticLogo(isDarkMode, 100.r),

              SizedBox(height: 20.h),

              // Application name
              Text(
                AppLocalizations.of(context)?.appName ?? 'Dripmandu',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w300,
                  color: context.colors.textPrimary,
                  letterSpacing: 2.w,
                ),
              ),

              SizedBox(height: 32.h),

              // Welcome message
              Text(
                AppLocalizations.of(context)?.welcomeBack ?? 'Welcome Back!',
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w700,
                  color: context.colors.textPrimary,
                  shadows: [
                    Shadow(
                      color: context.colors.textPrimary.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 8.h),

              // Dashboard subtitle
              Text(
                AppLocalizations.of(context)?.adminDashboard ??
                    'Admin Dashboard',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w400,
                  color: context.colors.textSecondary,
                ),
              ),

              SizedBox(height: 40.h),

              // Login form
              Container(
                margin: EdgeInsets.symmetric(horizontal: 24.w),
                child: _buildGlassLoginCard(isDarkMode),
              ),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the animated logo with gradient and glow effect.
  ///
  /// Creates a circular logo with:
  /// - Radial gradient background
  /// - Circular gradient overlay
  /// - Shadow/glow effect
  /// - Centered logo image
  Widget _buildStaticLogo(bool isDarkMode, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Outer radial gradient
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
          width: size * 0.7,
          height: size * 0.7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // Inner linear gradient
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colors.textPrimary,
                context.colors.primary.withOpacity(0.8),
              ],
            ),
            // Glow shadow effect
            boxShadow: [
              BoxShadow(
                color: context.colors.primary.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Center(
            child: Image.asset(
              Assets.icons.png.logo.path,
              width: size * 0.40,
              height: size * 0.40,
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the feature cards row displaying key platform features.
  ///
  /// Displays three glassmorphic cards:
  /// - Analytics: Real-time insights
  /// - Security: Enterprise grade
  /// - Performance: Lightning fast
  Widget _buildFeatures(bool isDarkMode) {
    final appLocalizations = AppLocalizations.of(context);

    final features = [
      {
        'icon': Icons.analytics_outlined,
        'title': appLocalizations?.dashboardAnalytics ?? 'Analytics',
        'description':
            appLocalizations?.realtimeInsights ?? 'Real-time insights',
      },
      {
        'icon': Icons.security_outlined,
        'title': appLocalizations?.securityFeatures ?? 'Security',
        'description': appLocalizations?.enterpriseGrade ?? 'Enterprise grade',
      },
      {
        'icon': Icons.speed_outlined,
        'title': appLocalizations?.performanceOptimized ?? 'Performance',
        'description': appLocalizations?.lightningFast ?? 'Lightning fast',
      },
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: features.map((feature) {
        return Container(
          width: 180.w,
          margin: EdgeInsets.symmetric(horizontal: 8.w),
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            // Glassmorphic gradient background
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withOpacity(0.1),
                      Colors.white.withOpacity(0.05),
                    ]
                  : [
                      Colors.white.withOpacity(0.8),
                      Colors.white.withOpacity(0.4),
                    ],
            ),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.2)
                  : Colors.black.withOpacity(0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDarkMode ? Colors.black : Colors.grey).withOpacity(
                  0.1,
                ),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Feature icon
                  Icon(
                    feature['icon'] as IconData,
                    size: 32.sp,
                    color: context.colors.primary,
                  ),
                  SizedBox(height: 8.h),
                  // Feature title
                  Text(
                    feature['title'] as String,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4.h),
                  // Feature description
                  Text(
                    feature['description'] as String,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.colors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Builds the glassmorphic login card container.
  ///
  /// Uses backdrop blur and gradient to create glass effect.
  Widget _buildGlassLoginCard(bool isDarkMode) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          padding: EdgeInsets.all(36.r),
          decoration: BoxDecoration(
            // Glassmorphic gradient
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withOpacity(0.15),
                      Colors.white.withOpacity(0.05),
                    ]
                  : [
                      Colors.white.withOpacity(0.9),
                      Colors.white.withOpacity(0.7),
                    ],
            ),
            borderRadius: BorderRadius.circular(28.r),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.2)
                  : Colors.black.withOpacity(0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDarkMode ? Colors.black : Colors.grey.shade300)
                    .withOpacity(0.2),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: _buildLoginForm(isDarkMode),
        ),
      ),
    );
  }

  /// Builds the login form with email, password fields and submit button.
  ///
  /// Includes:
  /// - Form validation
  /// - Real-time error handling
  /// - Remember me checkbox
  /// - Loading state handling
  Widget _buildLoginForm(bool isDarkMode) {
    final appLocalizations = AppLocalizations.of(context);

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Form title
              Text(
                appLocalizations?.adminLogin ?? 'Admin Login',
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w700,
                  color: context.colors.textPrimary,
                  shadows: [
                    Shadow(
                      color: context.colors.textPrimary.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 8.h),

              // Form subtitle
              Text(
                appLocalizations?.adminLoginSubtitle ??
                    'Access your admin dashboard',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: context.colors.textSecondary,
                ),
              ),

              SizedBox(height: 28.h),

              // Email input field
              _buildGlassTextField(
                label: appLocalizations?.email ?? 'Email',
                hintText: appLocalizations?.emailHint ?? 'admin@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                value: state.email,
                onChanged: (value) {
                  context.read<AuthBloc>().updateEmail(value);
                  if (_emailError != null) {
                    setState(() {
                      _emailError = null;
                    });
                  }
                },
                isDarkMode: isDarkMode,
                focusNode: _emailFocusNode,
                errorText: _emailError,
                validator: (value) {
                  // Check if email is empty
                  if (value == null || value.isEmpty) {
                    setState(() {
                      _emailError =
                          appLocalizations?.emailRequired ??
                          'Please enter your email';
                    });
                    return _emailError;
                  }
                  // Validate email format
                  if (!RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value)) {
                    setState(() {
                      _emailError =
                          appLocalizations?.invalidEmail ??
                          'Please enter a valid email';
                    });
                    return _emailError;
                  }
                  return null;
                },
              ),

              SizedBox(height: 18.h),

              // Password input field
              _buildGlassTextField(
                label: appLocalizations?.password ?? 'Password',
                hintText: '••••••••',
                icon: Icons.lock_outline,
                obscureText: !state.isPasswordVisible,
                value: state.password,
                onChanged: (value) {
                  context.read<AuthBloc>().updatePassword(value);
                  if (_passwordError != null) {
                    setState(() {
                      _passwordError = null;
                    });
                  }
                },
                isDarkMode: isDarkMode,
                focusNode: _passwordFocusNode,
                errorText: _passwordError,
                suffixIcon: IconButton(
                  icon: Icon(
                    state.isPasswordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20.sp,
                    color: context.colors.textSecondary,
                  ),
                  onPressed: () =>
                      context.read<AuthBloc>().togglePasswordVisibility(),
                ),
                validator: (value) {
                  // Check if password is empty
                  if (value == null || value.isEmpty) {
                    setState(() {
                      _passwordError =
                          appLocalizations?.passwordRequired ??
                          'Please enter your password';
                    });
                    return _passwordError;
                  }
                  // Validate minimum password length
                  if (value.length < 6) {
                    setState(() {
                      _passwordError =
                          appLocalizations?.invalidPassword ??
                          'Password is too short';
                    });
                    return _passwordError;
                  }
                  return null;
                },
              ),

              SizedBox(height: 18.h),

              // Remember me checkbox
              Row(
                children: [
                  SizedBox(
                    width: 20.w,
                    height: 20.h,
                    child: Checkbox(
                      value: state.rememberMe,
                      onChanged: (value) =>
                          context.read<AuthBloc>().toggleRememberMe(),
                      activeColor: context.colors.primary,
                      checkColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      side: BorderSide(
                        color: context.colors.textSecondary.withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    appLocalizations?.rememberMe ?? 'Remember me',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 28.h),

              // Login submit button
              _buildGlassButton(
                onPressed: state.status == AuthStatus.loading
                    ? null
                    : () {
                        // Validate form before submission
                        if (_formKey.currentState?.validate() ?? false) {
                          FocusScope.of(context).unfocus();
                          context.read<AuthBloc>().add(
                            LoginEvent(
                              email: state.email.trim(),
                              password: state.password,
                            ),
                          );
                        }
                      },
                isLoading: state.status == AuthStatus.loading,
                isDarkMode: isDarkMode,
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds a glassmorphic text field with validation and error handling.
  ///
  /// Features:
  /// - Backdrop blur effect
  /// - Dynamic border colors based on focus and error states
  /// - Icon indicators
  /// - Real-time error clearing on focus
  /// - Custom validation
  Widget _buildGlassTextField({
    required String label,
    required String hintText,
    required IconData icon,
    required String value,
    required Function(String) onChanged,
    required bool isDarkMode,
    required FocusNode focusNode,
    String? errorText,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Field label
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: 6.h),

        // Text input with glassmorphic effect
        ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: TextFormField(
              initialValue: value,
              onChanged: onChanged,
              onTap: () {
                // Clear errors when field is tapped
                if (hasError) {
                  if (focusNode == _emailFocusNode) {
                    setState(() {
                      _emailError = null;
                    });
                  } else if (focusNode == _passwordFocusNode) {
                    setState(() {
                      _passwordError = null;
                    });
                  }
                }
              },
              obscureText: obscureText,
              keyboardType: keyboardType,
              validator: validator,
              focusNode: focusNode,
              style: TextStyle(
                fontSize: 15.sp,
                color: context.colors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDarkMode
                    ? Colors.white.withOpacity(0.1)
                    : Colors.white.withOpacity(0.6),
                hintText: hintText,
                hintStyle: TextStyle(
                  fontSize: 14.sp,
                  color: context.colors.textSecondary.withOpacity(0.6),
                ),
                // Leading icon with dynamic color
                prefixIcon: Icon(
                  icon,
                  size: 20.sp,
                  color: hasError
                      ? context.colors.error
                      : focusNode.hasFocus
                      ? context.colors.primary
                      : context.colors.textSecondary,
                ),
                suffixIcon: suffixIcon,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 18.h,
                  horizontal: 16.w,
                ),
                // Default border
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(
                    color: hasError
                        ? context.colors.error
                        : focusNode.hasFocus
                        ? context.colors.primary
                        : isDarkMode
                        ? Colors.white.withOpacity(0.1)
                        : Colors.black.withOpacity(0.05),
                    width: hasError || focusNode.hasFocus ? 2 : 1,
                  ),
                ),
                // Enabled state border
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.1)
                        : Colors.black.withOpacity(0.05),
                    width: 1,
                  ),
                ),
                // Focused state border
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(
                    color: context.colors.primary,
                    width: 2,
                  ),
                ),
                // Error state border
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(color: context.colors.error, width: 2),
                ),
                // Focused error state border
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(color: context.colors.error, width: 2),
                ),
                // Hide default error text (custom error shown below)
                errorStyle: const TextStyle(height: 0, fontSize: 0),
              ),
            ),
          ),
        ),

        // Custom error message display
        if (hasError)
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 4.w),
            child: Text(
              errorText!,
              style: TextStyle(
                fontSize: 12.sp,
                color: context.colors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  /// Builds a glassmorphic gradient button with loading state.
  ///
  /// Displays loading indicator when authentication is in progress.
  Widget _buildGlassButton({
    required VoidCallback? onPressed,
    required bool isLoading,
    required bool isDarkMode,
  }) {
    final appLocalizations = AppLocalizations.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 56.h,
          decoration: BoxDecoration(
            // Primary gradient
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colors.primary,
                context.colors.primary.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: context.colors.primary.withOpacity(0.3),
              width: 1,
            ),
            // Glow shadow
            boxShadow: [
              BoxShadow(
                color: context.colors.primary.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(16.r),
              child: Center(
                child: isLoading
                    // Loading spinner
                    ? SizedBox(
                        width: 24.w,
                        height: 24.h,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5.w,
                        ),
                      )
                    // Button text
                    : Text(
                        appLocalizations?.login ?? 'Sign In',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.5.w,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a glassmorphic theme toggle button.
  ///
  /// Toggles between dark and light mode when pressed.
  Widget _buildThemeToggle(bool isDarkMode) {
    final bgColor = isDarkMode
        ? Colors.white.withOpacity(0.15)
        : Colors.black.withOpacity(0.1);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.read<ThemeCubit>().toggleTheme(),
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.2)
                      : Colors.black.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Theme icon
                  Icon(
                    !isDarkMode
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    size: 18.sp,
                    color: context.colors.textPrimary,
                  ),
                  SizedBox(width: 8.w),
                  // Theme label
                  Text(
                    !isDarkMode ? 'Dark' : 'Light',
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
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

  /// Builds a glassmorphic language toggle button.
  ///
  /// Toggles between English and Nepali locales when pressed.
  Widget _buildLanguageToggle(bool isDarkMode) {
    final localizationCubit = context.read<LocalizationCubit>();
    final currentLocale = localizationCubit.state.locale;
    final isEnglish = currentLocale.languageCode == 'en';
    final bgColor = isDarkMode
        ? Colors.white.withOpacity(0.15)
        : Colors.black.withOpacity(0.1);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => localizationCubit.toggleLocale(),
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.2)
                      : Colors.black.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Language icon
                  Icon(
                    Icons.language,
                    size: 18.sp,
                    color: context.colors.textPrimary,
                  ),
                  SizedBox(width: 8.w),
                  // Language label
                  Text(
                    !isEnglish ? 'English' : 'नेपाली',
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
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
