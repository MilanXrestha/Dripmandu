import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/cubit/localization_cubit.dart';
import '../../../../../core/localization/cubit/localization_state.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../cubits/form_cubit.dart';
import '../cubits/form_state.dart';
import '../widgets/glassmorphic_button.dart';
import '../widgets/glassmorphic_text_field.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/social_auth_button.dart';
import '../widgets/phone_auth_button.dart';
import '../widgets/phone_auth_dialog.dart';
import '../../../../../core/theme/app_colors_extension.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return BlocProvider(
      create: (context) => FormCubit(context),
      child: Builder(
        builder: (context) {
          _setupControllerListeners(context);

          return Scaffold(
            body: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                return LoadingOverlay(
                  isLoading: authState is AuthLoading,
                  message: l10n.loading,
                  child: BlocListener<AuthBloc, AuthState>(
                    listener: (context, authState) {
                      if (authState is AuthAuthenticated) {
                        context.go('/main');
                      } else if (authState is AuthError) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(authState.message)),
                        );
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        gradient: isDarkMode
                            ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colors.background,
                            colors.gradientMiddle,
                            colors.gradientEnd,
                          ],
                        )
                            : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            colors.background,
                            colors.background.withOpacity(0.95),
                            colors.gradientMiddle,
                          ],
                        ),
                      ),
                      child: SafeArea(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Column(
                              children: [
                                // Language Selector at the top
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      top: 16.h,
                                      right: 8.w,
                                    ),
                                    child: BlocBuilder<LocalizationCubit,
                                        LocalizationState>(
                                      builder: (context, state) {
                                        return _buildLanguageButton(
                                          context,
                                          state,
                                          isDarkMode,
                                          l10n,
                                          colors,
                                        );
                                      },
                                    ),
                                  ),
                                ),

                                SizedBox(height: 20.h),

                                // Main container for form
                                Container(
                                  padding: EdgeInsets.all(24.w),
                                  decoration: BoxDecoration(
                                    // Light mode: white with shadow, Dark mode: glass effect
                                    color: isDarkMode
                                        ? null
                                        : colors.surface.withOpacity(0.9),
                                    gradient: isDarkMode
                                        ? LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.white.withOpacity(0.1),
                                        Colors.white.withOpacity(0.05),
                                      ],
                                    )
                                        : null,
                                    borderRadius: BorderRadius.circular(30.r),
                                    border: Border.all(
                                      width: 1.5,
                                      color: isDarkMode
                                          ? Colors.white.withOpacity(0.2)
                                          : colors.textSecondary
                                          .withOpacity(0.1),
                                    ),
                                    boxShadow: [
                                      if (!isDarkMode)
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.08),
                                          blurRadius: 30,
                                          offset: const Offset(0, 10),
                                          spreadRadius: 0,
                                        ),
                                    ],
                                  ),
                                  child: BlocBuilder<FormCubit,
                                      FormValidationState>(
                                    builder: (context, formState) {
                                      return Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                        children: [
                                          SizedBox(height: 10.h),

                                          // Create Account Text
                                          Text(
                                            l10n.createAccount,
                                            style: AppTextStyles.h2.copyWith(
                                              color: colors.textPrimary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),

                                          SizedBox(height: 8.h),

                                          Text(
                                            l10n.signUpToStart,
                                            style: AppTextStyles.bodyMedium
                                                .copyWith(
                                              color: colors.textSecondary,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),

                                          SizedBox(height: 30.h),

                                          // Username Field
                                          GlassmorphicTextField(
                                            controller: _usernameController,
                                            labelText: l10n.username,
                                            prefixIcon: Icons.person_outline,
                                            isDarkMode: isDarkMode,
                                            errorText: formState.usernameError,
                                            onChanged: (value) {
                                              context
                                                  .read<FormCubit>()
                                                  .updateUsername(value);
                                            },
                                          ),

                                          SizedBox(
                                            height:
                                            formState.usernameError != null
                                                ? 5.h
                                                : 20.h,
                                          ),

                                          // Email Field
                                          GlassmorphicTextField(
                                            controller: _emailController,
                                            labelText: l10n.emailHint,
                                            prefixIcon: Icons.email_outlined,
                                            isDarkMode: isDarkMode,
                                            errorText: formState.emailError,
                                            onChanged: (value) {
                                              context
                                                  .read<FormCubit>()
                                                  .updateEmail(value);
                                            },
                                          ),

                                          SizedBox(
                                            height: formState.emailError != null
                                                ? 5.h
                                                : 20.h,
                                          ),

                                          // Password Field
                                          GlassmorphicTextField(
                                            controller: _passwordController,
                                            labelText: l10n.passwordHint,
                                            prefixIcon: Icons.lock_outline,
                                            isDarkMode: isDarkMode,
                                            obscureText: _obscurePassword,
                                            errorText: formState.passwordError,
                                            onChanged: (value) {
                                              context
                                                  .read<FormCubit>()
                                                  .updatePassword(value);
                                            },
                                            suffixIcon: IconButton(
                                              icon: Icon(
                                                _obscurePassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                    .visibility_off_outlined,
                                                color: colors.textSecondary,
                                                size: 22.sp,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  _obscurePassword =
                                                  !_obscurePassword;
                                                });
                                              },
                                            ),
                                          ),

                                          SizedBox(
                                            height:
                                            formState.passwordError != null
                                                ? 5.h
                                                : 20.h,
                                          ),

                                          // Confirm Password Field
                                          GlassmorphicTextField(
                                            controller:
                                            _confirmPasswordController,
                                            labelText: l10n.confirmPassword,
                                            prefixIcon: Icons.lock_outline,
                                            isDarkMode: isDarkMode,
                                            obscureText:
                                            _obscureConfirmPassword,
                                            errorText:
                                            formState.confirmPasswordError,
                                            onChanged: (value) {
                                              context
                                                  .read<FormCubit>()
                                                  .updateConfirmPassword(value);
                                            },
                                            suffixIcon: IconButton(
                                              icon: Icon(
                                                _obscureConfirmPassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                    .visibility_off_outlined,
                                                color: colors.textSecondary,
                                                size: 22.sp,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  _obscureConfirmPassword =
                                                  !_obscureConfirmPassword;
                                                });
                                              },
                                            ),
                                          ),

                                          SizedBox(
                                            height: formState
                                                .confirmPasswordError !=
                                                null
                                                ? 5.h
                                                : 20.h,
                                          ),

                                          // Terms and Conditions
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  SizedBox(
                                                    height: 24.h,
                                                    width: 24.w,
                                                    child: Checkbox(
                                                      value: formState
                                                          .agreedToTerms,
                                                      onChanged: (value) {
                                                        context
                                                            .read<FormCubit>()
                                                            .updateTermsAgreement(
                                                          value ?? false,
                                                        );
                                                      },
                                                      shape:
                                                      RoundedRectangleBorder(
                                                        borderRadius:
                                                        BorderRadius
                                                            .circular(4.r),
                                                      ),
                                                      checkColor: isDarkMode
                                                          ? Colors.black
                                                          : Colors.white,
                                                      fillColor:
                                                      WidgetStateProperty
                                                          .resolveWith(
                                                            (states) {
                                                          if (states.contains(
                                                              WidgetState
                                                                  .selected)) {
                                                            return colors
                                                                .primary;
                                                          }
                                                          return Colors
                                                              .transparent;
                                                        },
                                                      ),
                                                      side: BorderSide(
                                                        color: colors
                                                            .textSecondary
                                                            .withOpacity(0.5),
                                                        width: 1.5,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 8.w),
                                                  Expanded(
                                                    child: Text(
                                                      l10n.termsAndPolicy,
                                                      style: AppTextStyles
                                                          .bodyMedium
                                                          .copyWith(
                                                        color: colors
                                                            .textSecondary,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              // Error message for terms agreement
                                              if (formState.termsError != null)
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 16.w,
                                                    top: 8.h,
                                                  ),
                                                  child: Text(
                                                    formState.termsError!,
                                                    style: TextStyle(
                                                      color: colors.error,
                                                      fontSize: 12.sp,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),

                                          SizedBox(
                                            height: formState.termsError != null
                                                ? 15.h
                                                : 30.h,
                                          ),

                                          // Sign Up Button
                                          GlassmorphicButton(
                                            onPressed: () {
                                              final isValid = context
                                                  .read<FormCubit>()
                                                  .validateSignupForm();

                                              if (isValid) {
                                                context.read<AuthBloc>().add(
                                                  SignUpWithEmailPasswordEvent(
                                                    email: _emailController
                                                        .text,
                                                    password:
                                                    _passwordController
                                                        .text,
                                                    displayName:
                                                    _usernameController
                                                        .text,
                                                  ),
                                                );
                                              }
                                            },
                                            text: l10n.signUp.toUpperCase(),
                                            isDarkMode: isDarkMode,
                                          ),

                                          SizedBox(height: 30.h),

                                          // Or Continue With
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Divider(
                                                  color: colors.textSecondary
                                                      .withOpacity(0.3),
                                                  thickness: 0.5,
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 16.w),
                                                child: Text(
                                                  l10n.orContinueWith,
                                                  style: AppTextStyles
                                                      .bodyMedium
                                                      .copyWith(
                                                    color: colors.textSecondary,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Divider(
                                                  color: colors.textSecondary
                                                      .withOpacity(0.3),
                                                  thickness: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),

                                          SizedBox(height: 24.h),

                                          // Social Sign Up Buttons
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                            children: [
                                              // Google
                                              SocialAuthButton(
                                                onTap: () {
                                                  context.read<AuthBloc>().add(
                                                      SignInWithGoogleEvent());
                                                },
                                                iconPath: Assets
                                                    .icons.svg.icGoogle.path,
                                                isDarkMode: isDarkMode,
                                                width: 24.w,
                                                height: 24.w,
                                              ),

                                              // Facebook
                                              SocialAuthButton(
                                                onTap: () {
                                                  context.read<AuthBloc>().add(
                                                      SignInWithFacebookEvent());
                                                },
                                                iconPath: Assets
                                                    .icons.svg.icFacebook.path,
                                                isDarkMode: isDarkMode,
                                                width: 28.w,
                                                height: 28.w,
                                              ),

                                              // Phone
                                              PhoneAuthButton(
                                                onTap: () {
                                                  showDialog(
                                                    context: context,
                                                    builder: (context) =>
                                                        PhoneAuthDialog(
                                                            isDarkMode:
                                                            isDarkMode),
                                                  );
                                                },
                                                isDarkMode: isDarkMode,
                                              ),
                                            ],
                                          ),

                                          SizedBox(height: 30.h),

                                          // Already have an account?
                                          Center(
                                            child: Text(
                                              l10n.alreadyHaveAccount,
                                              style: AppTextStyles.bodyMedium
                                                  .copyWith(
                                                color: colors.textSecondary,
                                              ),
                                            ),
                                          ),

                                          // SIGN IN button
                                          TextButton(
                                            onPressed: () {
                                              context
                                                  .read<FormCubit>()
                                                  .resetForm();
                                              context.go('/login');
                                            },
                                            child: Text(
                                              l10n.signIn.toUpperCase(),
                                              style:
                                              AppTextStyles.button.copyWith(
                                                color: colors.primary,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),

                                          SizedBox(height: 10.h),
                                        ],
                                      );
                                    },
                                  ),
                                ),

                                SizedBox(height: 30.h),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _setupControllerListeners(BuildContext context) {
    _usernameController.addListener(() {
      if (context.mounted) {
        context.read<FormCubit>().updateUsername(_usernameController.text);
      }
    });

    _emailController.addListener(() {
      if (context.mounted) {
        context.read<FormCubit>().updateEmail(_emailController.text);
      }
    });

    _passwordController.addListener(() {
      if (context.mounted) {
        context.read<FormCubit>().updatePassword(_passwordController.text);
      }
    });

    _confirmPasswordController.addListener(() {
      if (context.mounted) {
        context
            .read<FormCubit>()
            .updateConfirmPassword(_confirmPasswordController.text);
      }
    });
  }

  Widget _buildLanguageButton(
      BuildContext context,
      LocalizationState state,
      bool isDarkMode,
      AppLocalizations l10n,
      colors,
      ) {
    final isEnglish = state.locale.languageCode == 'en';
    final flag = isEnglish ? Assets.icons.svg.icNepal : Assets.icons.svg.icUK;

    return GestureDetector(
      onTap: () {
        context.read<LocalizationCubit>().toggleLocale();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isDarkMode
              ? colors.textPrimary.withOpacity(0.1)
              : colors.surface.withOpacity(0.8),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isDarkMode
                ? colors.textPrimary.withOpacity(0.2)
                : colors.textSecondary.withOpacity(0.15),
            width: 1.5,
          ),
          boxShadow: isDarkMode
              ? null
              : [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Flag icon
            ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: SvgPicture.asset(
                flag.path,
                width: 20.w,
                height: 20.w,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 8.w),
            // Language text
            Text(
              isEnglish ? l10n.languageNe : l10n.languageEn,
              style: AppTextStyles.labelLarge.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}