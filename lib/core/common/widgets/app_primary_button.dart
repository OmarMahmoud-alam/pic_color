import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/app_motion.dart';
import 'package:pic_color/core/animation/app_press_effect.dart';
import 'package:pic_color/core/common/widgets/animated_chevron_trail.dart';
import 'package:pic_color/core/theme/theme.dart';

/// Shared primary call-to-action button (used by the login and verify-otp
/// features). Pure UI — takes everything it needs as parameters.
///
/// Motion: the whole button dips slightly while held, and the label/spinner
/// swap cross-fades instead of popping, so submitting a form reads as one
/// continuous gesture. Set [showChevronTrail] to add the animated forward
/// arrows used by the onboarding pill buttons. [height] defaults to the
/// forms' 52 and is only passed where a design calls for a taller bar.
class AppPrimaryButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final bool showChevronTrail;
  final double? height;

  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.backgroundColor,
    this.showChevronTrail = false,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !loading;

    return AppPressEffect(
      enabled: isEnabled,
      child: SizedBox(
        width: double.infinity,
        height: height ?? 52,
        child: ElevatedButton(
          onPressed: isEnabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? context.colors.primary,
            disabledBackgroundColor: context.colors.border,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
          child: AnimatedSwitcher(
            duration: AppMotion.medium,
            switchInCurve: AppMotion.enter,
            switchOutCurve: AppMotion.exit,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: loading
                ? const _ButtonSpinner(key: ValueKey('loading'))
                : _ButtonLabel(
                    key: const ValueKey('label'),
                    label: label,
                    isEnabled: isEnabled,
                    showChevronTrail: showChevronTrail,
                  ),
          ),
        ),
      ),
    );
  }
}

/// Label (plus the optional chevron trail) shown in the button's idle state.
class _ButtonLabel extends StatelessWidget {
  final String label;
  final bool isEnabled;
  final bool showChevronTrail;

  const _ButtonLabel({
    super.key,
    required this.label,
    required this.isEnabled,
    required this.showChevronTrail,
  });

  @override
  Widget build(BuildContext context) {
    final style = isEnabled
        ? context.textStyles.button
        : context.textStyles.button.copyWith(
            color: context.colors.textPlaceholder,
          );

    // A narrow button (the eyedropper's row) shrinks its label rather
    // than wrapping it onto two lines.
    if (!showChevronTrail) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, style: style, maxLines: 1),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedChevronTrail(color: style.color, animate: isEnabled),
        const SizedBox(width: 10),
        Text(label, style: style),
      ],
    );
  }
}

/// In-button progress indicator shown while the action is running.
class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(
        strokeWidth: 2.4,
        valueColor: AlwaysStoppedAnimation<Color>(context.colors.onPrimary),
      ),
    );
  }
}
