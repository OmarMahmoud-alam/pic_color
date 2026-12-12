import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'onboarding_pill_button.dart';

/// "Next" listed first so RTL puts it on the right, as in Figma.
class OnboardingNavRow extends StatelessWidget {
  final String skipLabel;
  final String nextLabel;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const OnboardingNavRow({
    super.key,
    required this.skipLabel,
    required this.nextLabel,
    required this.onSkip,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OnboardingPillButton(label: nextLabel, onTap: onNext),
        TextButton(
          onPressed: onSkip,
          child: Text(
            skipLabel,
            style: context.textStyles.onboardingActionLabel.copyWith(
              color: context.colors.divider,
            ),
          ),
        ),
      ],
    );
  }
}
