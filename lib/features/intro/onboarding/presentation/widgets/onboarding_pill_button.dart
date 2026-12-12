import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/app_press_effect.dart';
import 'package:pic_color/core/common/widgets/animated_chevron_trail.dart';
import 'package:pic_color/core/theme/theme.dart';

/// Chevron listed before the label so RTL puts it on the right, as in Figma.
class OnboardingPillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool fullWidth;

  const OnboardingPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppPressEffect(
      child: SizedBox(
        width: fullWidth ? double.infinity : null,
        height: 50,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: context.colors.onPrimary,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedChevronTrail(color: context.colors.primary),
              const SizedBox(width: 10),
              Text(
                label,
                style: context.textStyles.onboardingActionLabel.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
