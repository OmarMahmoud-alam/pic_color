import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:pic_color/core/animation/app_motion.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/core/utils/app_assets.dart';

/// The triple chevron trail that sits inside the app's action buttons
/// (Figma: 3x stacked "keyboard_arrow_down" icons), animated as a forward
/// chase: a bright pulse travels along the three arrows and each one nudges
/// slightly ahead as it lights up, so the button reads as "go".
///
/// Orientation follows the Figma source: the base asset points down in its
/// original orientation and is rotated a quarter turn here — never
/// pre-flipped as an asset, and never re-mirrored per locale, because the
/// design uses this same fixed "forward" motif on every screen regardless
/// of the surrounding RTL text (rules 12 and 17). The chase therefore also
/// travels in the direction the arrows point, not in reading order.
///
/// Only the opacity and offset layers animate — the three [SvgPicture]s are
/// built once and reused across frames, so a looping animation costs paint
/// work rather than a rebuild per frame.
class AnimatedChevronTrail extends StatefulWidget {
  final Color? color;
  final bool animate;

  const AnimatedChevronTrail({super.key, this.color, this.animate = true});

  /// Number of chevrons in the trail.
  static const int _count = 3;

  /// How far apart (as a fraction of one loop) consecutive chevrons peak.
  static const double _phaseStep = 0.16;

  @override
  State<AnimatedChevronTrail> createState() => _AnimatedChevronTrailState();
}

class _AnimatedChevronTrailState extends State<AnimatedChevronTrail>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.chevronTrail,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant AnimatedChevronTrail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate == oldWidget.animate) return;
    if (widget.animate) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chevron = Transform.rotate(
      angle: -math.pi / 2,
      child: SvgPicture.asset(
        AppAssets.icChevron,
        width: 16,
        height: 16,
        colorFilter: ColorFilter.mode(
          widget.color ?? context.colors.primary,
          BlendMode.srcIn,
        ),
      ),
    );

    return RepaintBoundary(
      child: SizedBox(
        width: 32,
        height: 16,
        child: Stack(
          children: List.generate(AnimatedChevronTrail._count, (index) {
            final pulse = _ChevronPulse(
              index * AnimatedChevronTrail._phaseStep,
            );

            // Physical `left` (not directional) on purpose: the trail is
            // pinned pointing right, so its own layout axis is pinned too.
            return Positioned(
              left: (index * 8).toDouble(),
              child: FadeTransition(
                opacity: _controller.drive(
                  Tween<double>(begin: 0.3, end: 1).chain(pulse),
                ),
                child: SlideTransition(
                  position: _controller.drive(
                    Tween<Offset>(
                      begin: Offset.zero,
                      end: const Offset(0.2, 0),
                    ).chain(pulse),
                  ),
                  child: chevron,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Maps the shared loop position to a single chevron's 0..1 brightness.
///
/// A sine bump gives one smooth peak per loop; cubing it narrows that peak
/// so the highlight reads as a pulse travelling along the trail instead of
/// all three arrows breathing together. [phaseShift] is what puts each
/// chevron a step behind the one before it.
class _ChevronPulse extends Animatable<double> {
  final double phaseShift;

  const _ChevronPulse(this.phaseShift);

  @override
  double transform(double t) {
    final phase = (t - phaseShift) % 1.0;
    final wave = math.sin(phase * math.pi);
    return wave <= 0 ? 0 : wave * wave * wave;
  }
}
