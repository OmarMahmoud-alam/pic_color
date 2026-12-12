import 'package:flutter/material.dart';

import 'package:pic_color/core/common/widgets/app_background_ellipses.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/intro/onboarding/presentation/sections/onboarding_carousel_section.dart';
import 'package:pic_color/features/intro/onboarding/presentation/sections/onboarding_controls_section.dart';
import 'package:pic_color/features/intro/onboarding/presentation/sections/onboarding_listener_section.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.primary,
      body: const OnboardingListenerSection(
        child: Stack(
          children: [
            Positioned.fill(child: AppBackgroundEllipses()),
            SafeArea(
              child: Column(
                children: [
                  Expanded(child: OnboardingCarouselSection()),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(24, 0, 24, 50),
                    child: OnboardingControlsSection(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
