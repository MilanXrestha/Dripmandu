import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../../core/localization/cubit/localization_cubit.dart';
import '../../../../../core/localization/cubit/localization_state.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../data/models/onboarding_model.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../bloc/onboarding_state.dart';
import '../widgets/onboarding_content.dart';
import '../widgets/slide_to_start_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (context) => OnboardingBloc(),
      child: BlocConsumer<OnboardingBloc, OnboardingState>(
        listener: (context, state) {
          if (state.onboardingComplete) {
            context.go('/login');
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: colors.background,
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: isDarkMode ? colors.backgroundGradient : null,
                color: isDarkMode ? null : colors.background,
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // Top bar
                    _buildTopBar(context, colors, isDarkMode, l10n, state),

                    // Page view
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        physics: const ClampingScrollPhysics(),
                        itemCount: onboardingData.length,
                        onPageChanged: (index) {
                          context.read<OnboardingBloc>().add(
                            OnboardingPageChanged(index),
                          );
                        },
                        itemBuilder: (context, index) {
                          return OnboardingContent(
                            model: onboardingData[index],
                          );
                        },
                      ),
                    ),

                    // Bottom navigation
                    _buildBottomNavigation(
                      context,
                      colors,
                      isDarkMode,
                      l10n,
                      state,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    colors,
    bool isDarkMode,
    AppLocalizations l10n,
    OnboardingState state,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Language selector
          _buildLanguageSelector(context, isDarkMode, l10n),

          // Skip button (hide on last page)
          if (!state.isLastPage)
            GestureDetector(
              onTap: () {
                context.read<OnboardingBloc>().add(OnboardingCompleted());
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? colors.textPrimary.withOpacity(0.1)
                      : colors.textPrimary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isDarkMode
                        ? colors.textPrimary.withOpacity(0.2)
                        : colors.textPrimary.withOpacity(0.15),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  l10n.skip,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            SizedBox(width: 70.w), // Placeholder for alignment
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(
    BuildContext context,
    colors,
    bool isDarkMode,
    AppLocalizations l10n,
    OnboardingState state,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Page indicator
          SmoothPageIndicator(
            controller: _pageController,
            count: onboardingData.length,
            effect: ExpandingDotsEffect(
              dotHeight: 8.h,
              dotWidth: 8.w,
              expansionFactor: 4,
              spacing: 8.w,
              activeDotColor: colors.primary,
              dotColor: isDarkMode
                  ? colors.textSecondary.withOpacity(0.3)
                  : colors.textSecondary.withOpacity(0.2),
            ),
          ),

          SizedBox(height: 24.h),

          // Navigation button or slide button
          if (state.isLastPage)
            // Slide to start button for last page
            SlideToStartButton(
              onSlideComplete: () {
                context.read<OnboardingBloc>().add(OnboardingCompleted());
              },
              isDarkMode: isDarkMode,
              text: l10n.getStarted,
            )
          else
            // Next button for other pages
            _buildNextButton(context, colors, isDarkMode, l10n, state),
        ],
      ),
    );
  }

  Widget _buildNextButton(
    BuildContext context,
    colors,
    bool isDarkMode,
    AppLocalizations l10n,
    OnboardingState state,
  ) {
    return GestureDetector(
      onTap: () {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOutCubic,
        );
      },
      child: Container(
        width: double.infinity,
        height: 56.h,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.next,
                style: AppTextStyles.buttonLarge.copyWith(
                  color: isDarkMode ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.arrow_forward_rounded,
                color: isDarkMode ? Colors.black : Colors.white,
                size: 20.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(
    BuildContext context,
    bool isDarkMode,
    AppLocalizations l10n,
  ) {
    final colors = context.colors;

    return BlocBuilder<LocalizationCubit, LocalizationState>(
      builder: (context, state) {
        final isEnglish = state.locale.languageCode == 'en';
        final flag = isEnglish
            ? Assets.icons.svg.icNepal
            : Assets.icons.svg.icUK;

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
      },
    );
  }
}
