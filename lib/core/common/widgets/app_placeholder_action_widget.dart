import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/app_press_effect.dart';
import 'package:pic_color/core/theme/theme.dart';

/// The retry pill under a placeholder — "حاول مرة أخرى".
///
/// Deliberately not [AppPrimaryButton]: that one is a full-width form submit,
/// and a placeholder's action is a suggestion, not the point of the screen.
/// It stays tonal (the accent at low opacity, no fill and no shadow) so the
/// emblem above it remains the focus, and dips on press like every other
/// tappable surface in the app.
class AppPlaceholderActionWidget extends StatelessWidget {
  final String label;
  final Color accent;
  final VoidCallback onPressed;

  const AppPlaceholderActionWidget({
    super.key,
    required this.label,
    required this.accent,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(100);

    return AppPressEffect(
      child: Material(
        color: accent.withValues(alpha: 0.10),
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 20,
              vertical: 10,
            ),
            // Children are ordered start -> end; the Row mirrors itself under
            // RTL, so the refresh glyph leads in both directions.
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh_rounded, size: 16, color: accent),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: context.textStyles.link.copyWith(color: accent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
