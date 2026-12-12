import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// A pin: a dot in the color with a ring that stands out on it, and its
/// code under it (F10).
class PinMarkerWidget extends StatelessWidget {
  const PinMarkerWidget({
    super.key,
    required this.color,
    required this.ring,
    required this.label,
    required this.lit,
    required this.onTap,
    required this.onLongPress,
  });

  static const double dotSize = 26;

  final ArgbColor color;
  final ArgbColor ring;
  final String label;

  /// This pin's color is the highlighted one.
  final bool lit;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: Color(color.opaque.value),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Color(ring.value),
                  width: lit ? 4 : 2.5,
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x66000000), blurRadius: 6),
                ],
              ),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: context.colors.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                label,
                textDirection: TextDirection.ltr,
                style: context.textStyles.label.copyWith(fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
