import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../data/models/onboarding_model.dart';

class OnboardingContent extends StatelessWidget {
  final OnboardingModel model;

  const OnboardingContent({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 20.h),

            // Lottie animation with container
            SizedBox(
              height: 300.h,
              child: Lottie.asset(
                model.lottieAsset,
                fit: BoxFit.contain,
                alignment: Alignment.center,
              ),
            ),

            SizedBox(height: 40.h),

            // Title text
            Text(
              _getLocalizedString(l10n, model.titleKey),
              style: AppTextStyles.h2.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 16.h),

            // Description text
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                _getLocalizedString(l10n, model.descriptionKey),
                style: AppTextStyles.bodyLarge.copyWith(
                  color: colors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  String _getLocalizedString(AppLocalizations l10n, String key) {
    switch (key) {
      case 'onboarding_title_1':
        return l10n.onboarding_title_1;
      case 'onboarding_title_2':
        return l10n.onboarding_title_2;
      case 'onboarding_title_3':
        return l10n.onboarding_title_3;
      case 'onboarding_desc_1':
        return l10n.onboarding_desc_1;
      case 'onboarding_desc_2':
        return l10n.onboarding_desc_2;
      case 'onboarding_desc_3':
        return l10n.onboarding_desc_3;
      default:
        return 'Missing translation';
    }
  }
}