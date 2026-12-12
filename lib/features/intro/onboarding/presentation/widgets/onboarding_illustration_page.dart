import 'package:flutter/material.dart';
import 'package:pic_color/translate/translate.dart';

import 'package:pic_color/core/theme/theme.dart';
import '../cubit/onboarding_page_content.dart';

class OnboardingIllustrationPage extends StatelessWidget {
  final OnboardingPageContent content;

  const OnboardingIllustrationPage({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;

    final page = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 314,
          height: 216,
          child: Image.asset(
            content.illustration,
            fit: BoxFit.contain,
            cacheWidth: (314 * devicePixelRatio).round(),
            cacheHeight: (216 * devicePixelRatio).round(),
          ),
        ),
        const SizedBox(height: 134),
        SizedBox(
          width: 345,
          child: Text(
            content.titleKey.tr(context),
            textAlign: TextAlign.center,
            style: context.textStyles.onboardingTitle,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 345,
          child: Text(
            content.subtitleKey.tr(context),
            textAlign: TextAlign.center,
            style: context.textStyles.onboardingSubtitle,
          ),
        ),
      ],
    );

    // Scrolls instead of overflowing on viewports shorter than the design.
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: page,
          ),
        );
      },
    );
  }
}
