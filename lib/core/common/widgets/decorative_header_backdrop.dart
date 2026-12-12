import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Decorative purple-header backdrop shared by every screen that opens on a
/// primary-color header (Login, Verify OTP, ...): a faint line pattern, a
/// soft glow blob, and a rotated brand watermark. Pure UI — every asset path
/// comes in as a parameter, so each screen supplies its own exports (they're
/// cropped to that screen's own header height in Figma) instead of this
/// widget hardcoding one screen's assets.
///
/// It paints the primary fill itself rather than letting the scaffold's
/// background show through the artwork. That is what frees the pages below
/// to use a white scaffold, so nothing purple can leak out around the
/// bottom navigation bar.
///
/// Must be the first child of a [Stack] (or wrapped in [Positioned.fill|
/// SizedBox.expand]) so it sizes to the header behind which it sits.
class DecorativeHeaderBackdrop extends StatelessWidget {
  final String backdropAsset;
  final String glowAsset;
  final String? watermarkAsset;

  const DecorativeHeaderBackdrop({
    super.key,
    required this.backdropAsset,
    required this.glowAsset,
    this.watermarkAsset,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: context.colors.primary),
          Image.asset(backdropAsset, fit: BoxFit.cover),
          PositionedDirectional(
            bottom: -152,
            end: -95,
            child: Transform.rotate(
              angle: -42.27 * math.pi / 180,
              child: Transform.flip(
                flipY: true,
                child: Image.asset(glowAsset, width: 448.6, height: 449.24),
              ),
            ),
          ),
          if (watermarkAsset != null)
            PositionedDirectional(
              bottom: -70,
              end: -47,
              child: Transform.rotate(
                angle: math.pi,
                child: Transform.flip(
                  flipY: true,
                  child: SvgPicture.asset(
                    watermarkAsset!,
                    width: 170,
                    height: 170,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
