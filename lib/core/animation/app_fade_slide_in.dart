import 'dart:async';

import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/app_motion.dart';

/// Fades a widget in while sliding it a short distance into place.
///
/// This is the app's single entrance animation. Give sibling blocks an
/// increasing [index] and they arrive one after another (a stagger), which
/// is what turns "the screen appeared" into "the screen assembled itself".
///
/// The animation runs once per mount: rebuilds triggered by new cubit data
/// update the child without replaying it, so a list that refreshes in place
/// never flickers.
///
/// [beginOffset] is expressed as a fraction of the child's own size, and its
/// horizontal component is mirrored under RTL — a widget asked to enter from
/// the reading-start edge does so in both directions.
class AppFadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration duration;
  final Duration delay;
  final Offset beginOffset;
  final Curve curve;

  const AppFadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = AppMotion.slow,
    this.delay = Duration.zero,
    this.beginOffset = const Offset(0, 0.08),
    this.curve = AppMotion.enter,
  });

  @override
  State<AppFadeSlideIn> createState() => _AppFadeSlideInState();
}

class _AppFadeSlideInState extends State<AppFadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: widget.beginOffset,
    end: Offset.zero,
  ).animate(_fade);

  Timer? _startTimer;

  @override
  void initState() {
    super.initState();
    final delay = widget.delay + AppMotion.staggerFor(widget.index);
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      _startTimer = Timer(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        textDirection: Directionality.of(context),
        child: widget.child,
      ),
    );
  }
}
