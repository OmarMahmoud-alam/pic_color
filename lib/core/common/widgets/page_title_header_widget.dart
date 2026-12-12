import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:pic_color/core/animation/app_press_effect.dart';
import 'package:pic_color/core/common/widgets/decorative_header_backdrop.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/core/utils/app_assets.dart';

/// Purple header bar shared by simple sub-pages that open with a centered
/// title and a back button (FAQ, About App, Contact Us, ...): the shared
/// [DecorativeHeaderBackdrop] behind a rotated logo-mark watermark and a
/// title row. Pure UI — no cubit access; navigation defaults to popping the
/// current route.
class PageTitleHeaderWidget extends StatelessWidget {
  final String title;
  final VoidCallback? onBackTap;
  final bool showBackButton;

  const PageTitleHeaderWidget({
    super.key,
    required this.title,
    this.onBackTap,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecorativeHeaderBackdrop(
            backdropAsset: AppAssets.authHeaderBackdrop,
            glowAsset: AppAssets.authHeaderGlow,
          ),
        ),
        PositionedDirectional(
          top: 71,
          start: -44,
          child: Transform.rotate(
            angle: math.pi,
            child: Transform.flip(
              flipY: true,
              child: SvgPicture.asset(
                AppAssets.authHeaderLogoMark,
                width: 170,
                height: 170,
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: SizedBox(
            height: 87,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox(width: double.infinity),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 64,
                  ),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.textStyles.pageTitle,
                  ),
                ),
                if (showBackButton)
                  PositionedDirectional(
                    start: 24,
                    child: _HeaderBackButton(
                      onTap:
                          onBackTap ??
                          () {
                            if (context.canPop()) context.pop();
                          },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The circular back control at the header's reading start.
///
/// The asset is the design's base arrow, which points right for Arabic. It is
/// a directional glyph, so it is mirrored under LTR — otherwise the English
/// build shows a right-pointing arrow on a button that goes back.
class _HeaderBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _HeaderBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;

    return AppPressEffect(
      scale: 0.9,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Material(
            color: Colors.white.withValues(alpha: 0.07),
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Center(
                  child: Transform.flip(
                    flipX: isLtr,
                    child: SvgPicture.asset(
                      AppAssets.icArrowBack,
                      width: 20,
                      height: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
