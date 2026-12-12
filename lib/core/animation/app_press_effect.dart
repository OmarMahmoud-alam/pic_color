import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/app_motion.dart';

/// Adds a subtle "press down" scale to any tappable widget.
///
/// It listens to raw pointer events rather than wrapping the child in a
/// [GestureDetector], so the button underneath keeps receiving its own taps
/// — nothing is intercepted, only observed. That is what lets it sit around
/// an existing [ElevatedButton] without competing for the gesture.
class AppPressEffect extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final double scale;

  const AppPressEffect({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.97,
  });

  @override
  State<AppPressEffect> createState() => _AppPressEffectState();
}

class _AppPressEffectState extends State<AppPressEffect> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: AppMotion.fast,
        curve: AppMotion.gentle,
        child: widget.child,
      ),
    );
  }
}
