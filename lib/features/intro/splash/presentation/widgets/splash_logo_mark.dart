import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/core/utils/app_assets.dart';

/// The mark (same place and size as the native launch screen, so the hand
/// over does not jump), then the name fading in under it.
class SplashLogoMark extends StatelessWidget {
  final Animation<double> opacity;
  final Animation<double> scale;

  const SplashLogoMark({super.key, required this.opacity, required this.scale});

  /// The size the Android 12+ system splash draws the icon's mark at
  /// (and the pre-12 launch bitmap).
  static const double markSize = 150;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        ScaleTransition(
          scale: scale,
          child: Image.asset(
            AppAssets.splashMark,
            width: markSize,
            height: markSize,
          ),
        ),
        Positioned(
          top: markSize + 24,
          child: FadeTransition(
            opacity: opacity,
            child: Text(
              'Pic Color',
              textDirection: TextDirection.ltr,
              style: context.textStyles.title.copyWith(
                color: context.colors.textPrimary,
                fontSize: 26,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
