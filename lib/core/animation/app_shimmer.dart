import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/app_motion.dart';
import 'package:pic_color/core/theme/theme.dart';

/// Wraps a skeleton subtree in a looping light sweep.
///
/// One [AppShimmer] drives a whole skeleton screen: a single
/// [AnimationController] and a single [ShaderMask] repaint per frame,
/// instead of one controller per placeholder box. Put it once around the
/// screen's skeleton and fill the subtree with plain `SkeletonBox`es.
///
/// The sweep is a translucent *highlight* rather than an opaque colour
/// replacement, which is why a skeleton can keep its real white card shells:
/// the sheen brightens the grey placeholder blocks and leaves white surfaces
/// untouched, so the loading state already has the shape of the screen.
///
/// The sweep follows the reading direction — right-to-left under the app's
/// default Arabic locale, left-to-right when the app is flipped to English.
class AppShimmer extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final Color? highlightColor;

  /// Defaults to the theme surface color.

  const AppShimmer({
    super.key,
    required this.child,
    this.enabled = true,
    this.highlightColor,
  });

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.shimmer,
  );

  @override
  void initState() {
    super.initState();
    if (widget.enabled) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant AppShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled == oldWidget.enabled) return;
    if (widget.enabled) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    final isRtl = Directionality.of(context) == TextDirection.rtl;

    // The subtree is static, so it is passed as `child` and built once —
    // only the ShaderMask above it is rebuilt on every frame.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => _sweep(isRtl).createShader(bounds),
            child: child,
          );
        },
      ),
    );
  }

  /// A translucent band slid across the bounds by a full width and a half
  /// in each direction, so the highlight enters and leaves cleanly instead
  /// of popping at the edges.
  LinearGradient _sweep(bool isRtl) {
    final progress = AppMotion.gentle.transform(_controller.value);
    final travel = (progress * 3) - 1.5;
    final base = widget.highlightColor ?? context.colors.surface;
    final highlight = base.withValues(alpha: 0.65);

    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [base.withValues(alpha: 0), highlight, base.withValues(alpha: 0)],
      stops: const [0.3, 0.5, 0.7],
      transform: _SweepTransform(isRtl ? -travel : travel),
    );
  }
}

/// Slides a gradient horizontally by a fraction of the painted bounds.
class _SweepTransform extends GradientTransform {
  final double percent;

  const _SweepTransform(this.percent);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * percent, 0, 0);
  }
}
