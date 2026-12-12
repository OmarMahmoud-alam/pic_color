import 'package:pic_color/core/utils/app_assets.dart';

/// Holds translation keys, so widgets pick up locale changes.
class OnboardingPageContent {
  final String illustration;
  final String titleKey;
  final String subtitleKey;

  const OnboardingPageContent({
    required this.illustration,
    required this.titleKey,
    required this.subtitleKey,
  });
}

const List<OnboardingPageContent> onboardingPages = [
  OnboardingPageContent(
    illustration: AppAssets.onboardingIllustration1,
    titleKey: 'onboarding.title1',
    subtitleKey: 'onboarding.subtitle1',
  ),
  OnboardingPageContent(
    illustration: AppAssets.onboardingIllustration2,
    titleKey: 'onboarding.title2',
    subtitleKey: 'onboarding.subtitle2',
  ),
  OnboardingPageContent(
    illustration: AppAssets.onboardingIllustration3,
    titleKey: 'onboarding.title3',
    subtitleKey: 'onboarding.subtitle3',
  ),
];
