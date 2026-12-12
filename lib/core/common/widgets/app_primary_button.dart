import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/app_motion.dart';
import 'package:pic_color/core/animation/app_press_effect.dart';
import 'package:pic_color/core/theme/theme.dart';

/// Shared primary call-to-action button. Pure UI — takes everything it needs
/// as parameters.
///
/// Motion: the whole button dips slightly while held, and the label/spinner
/// swap cross-fades instead of popping. [height] defaults to 52 and is only
/// passed where a design calls for a taller bar.
class AppPrimaryButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final double? height;

  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.backgroundColor,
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
                  ),
          ),
        ),
      ),
    );
  }
}

/// Label shown in the button's idle state.
class _ButtonLabel extends StatelessWidget {
  final String label;
  final bool isEnabled;

  const _ButtonLabel({super.key, required this.label, required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    final style = isEnabled
        ? context.textStyles.button
        : context.textStyles.button.copyWith(
            color: context.colors.textPlaceholder,
          );

    // A narrow button (the eyedropper's row) shrinks its label rather
    // than wrapping it onto two lines.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label, style: style, maxLines: 1),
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
