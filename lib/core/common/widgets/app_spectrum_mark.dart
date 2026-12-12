import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// The Pic Color mark: a spectrum ring around a graphite disc with an
/// eyedropper. Used by the floating bubble (FigCraft O1), onboarding (01) and
/// the home bubble card (02).
class AppSpectrumMark extends StatelessWidget {
  const AppSpectrumMark({super.key, this.size = 56, this.shadow = false});

  final double size;
  final bool shadow;

  /// Evenly spaced hues: the ring shows "every color", not a brand.
  static final List<Color> _spectrum = [
    for (var hue = 0; hue <= 360; hue += 45)
      HSVColor.fromAHSV(1, hue % 360.0, 0.72, 1).toColor(),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsetsDirectional.all(size * 0.054),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(
          colors: _spectrum,
          transform: const GradientRotation(-math.pi / 2),
        ),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: context.colors.shadow.withValues(alpha: 0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.colors.background,
        ),
        child: Icon(
          Icons.colorize_rounded,
          size: size * 0.43,
          color: context.colors.textPrimary,
        ),
      ),
    );
  }
}
