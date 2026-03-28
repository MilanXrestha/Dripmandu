import '../../../../../generated/assets.gen.dart';

class OnboardingModel {
  final String lottieAsset;
  final String titleKey;
  final String descriptionKey;

  const OnboardingModel({
    required this.lottieAsset,
    required this.titleKey,
    required this.descriptionKey,
  });
}

// Onboarding content with localization keys
final List<OnboardingModel> onboardingData = [
  OnboardingModel(
    lottieAsset: Assets.animations.shopping.replaceFirst(
      'packages/esports/',
      '',
    ),
    titleKey: 'onboarding_title_1',
    descriptionKey: 'onboarding_desc_1',
  ),
  OnboardingModel(
    lottieAsset: Assets.animations.delivery.replaceFirst(
      'packages/esports/',
      '',
    ),
    titleKey: 'onboarding_title_2',
    descriptionKey: 'onboarding_desc_2',
  ),
  OnboardingModel(
    lottieAsset: Assets.animations.payment.replaceFirst(
      'packages/esports/',
      '',
    ),
    titleKey: 'onboarding_title_3',
    descriptionKey: 'onboarding_desc_3',
  ),
];
