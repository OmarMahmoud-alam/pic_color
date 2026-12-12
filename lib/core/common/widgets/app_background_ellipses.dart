import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Two soft glow blobs behind the Primary/500 background — shared by Splash
/// and Onboarding (Figma: "Ellipse 2" / "Ellipse 3"). Purely decorative, so
/// approximated with a radial-gradient fade rather than a real blur filter.
class AppBackgroundEllipses extends StatelessWidget {
  const AppBackgroundEllipses({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [
        PositionedDirectional(top: 86, start: 2, child: _GlowEllipse()),
        PositionedDirectional(top: 401, start: 176, child: _GlowEllipse()),
      ],
    );
  }
}

class _GlowEllipse extends StatelessWidget {
  const _GlowEllipse();

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Container(
        width: 376,
        height: 244,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              context.colors.secondary.withValues(alpha: 0.35),
              context.colors.secondary.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}
