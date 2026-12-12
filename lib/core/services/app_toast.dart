import 'dart:async';

import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/app_motion.dart';
import 'package:pic_color/core/common/widgets/app_toast_card_widget.dart';
import 'package:pic_color/core/common/widgets/app_toast_kind.dart';

/// The app's single way of reporting the outcome of an action — every API
/// failure, every confirmation.
///
/// It replaces `ScaffoldMessenger.showSnackBar` everywhere for two reasons:
/// the toast lands at the top, clear of the bottom navigation bar and of the
/// action buttons the provider just pressed, and it is inserted into the
/// *root* overlay, so a failure raised from inside a bottom sheet is actually
/// visible instead of being painted behind it.
///
/// Only one toast exists at a time: a second call replaces the first rather
/// than queueing behind it, because a provider tapping quickly cares about
/// the latest result, not the backlog.
///
/// Callers pass copy that is already localized — this layer never translates.
class AppToast {
  const AppToast._();

  static OverlayEntry? _current;

  /// Reports a failed API call. [message] should be the server's own message
  /// where there is one, falling back to the feature's copy.
  static void failure(BuildContext context, String message) =>
      show(context, message: message, kind: AppToastKind.failure);

  static void success(BuildContext context, String message) =>
      show(context, message: message, kind: AppToastKind.success);

  static void info(BuildContext context, String message) =>
      show(context, message: message, kind: AppToastKind.info);

  static void show(
    BuildContext context, {
    required String message,
    AppToastKind kind = AppToastKind.info,
  }) {
    final text = message.trim();
    if (text.isEmpty) return;

    // Root overlay: keeps the toast above modal sheets and dialogs.
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay != null) showIn(overlay, message: text, kind: kind);
  }

  /// For callers above the navigator (the app root), where no overlay is an
  /// ancestor: pass `navigatorKey.currentState!.overlay`.
  static void showIn(
    OverlayState overlay, {
    required String message,
    AppToastKind kind = AppToastKind.info,
  }) {
    final text = message.trim();
    if (text.isEmpty) return;

    dismiss();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _AppToastHost(
        message: text,
        kind: kind,
        onDismissed: () => _remove(entry),
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  /// Takes down the visible toast immediately, skipping its exit animation.
  static void dismiss() {
    _current?.remove();
    _current = null;
  }

  /// Removes [entry] only while it is still the live one — a toast that has
  /// already been replaced must not remove its successor.
  static void _remove(OverlayEntry entry) {
    if (!identical(_current, entry)) return;
    entry.remove();
    _current = null;
  }
}

/// Owns one toast's lifetime: slides it in, holds it for the kind's duration,
/// then retracts it and asks to be removed. Also handles the swipe-up and
/// close-button dismissals, which skip straight to removal since the gesture
/// already animated the card away.
class _AppToastHost extends StatefulWidget {
  final String message;
  final AppToastKind kind;
  final VoidCallback onDismissed;

  const _AppToastHost({
    required this.message,
    required this.kind,
    required this.onDismissed,
  });

  @override
  State<_AppToastHost> createState() => _AppToastHostState();
}

class _AppToastHostState extends State<_AppToastHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.medium,
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.enter,
    reverseCurve: AppMotion.exit,
  );

  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -0.6),
    end: Offset.zero,
  ).animate(_fade);

  Timer? _timer;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.kind.duration, _retract);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Times out: plays the exit animation, then removes.
  Future<void> _retract() async {
    if (_leaving) return;
    _leaving = true;
    _timer?.cancel();
    await _controller.reverse();
    if (!mounted) return;
    widget.onDismissed();
  }

  /// Dismissed by hand: the card is already gone, so remove at once.
  void _removeNow() {
    if (_leaving) return;
    _leaving = true;
    _timer?.cancel();
    widget.onDismissed();
  }

  @override
  Widget build(BuildContext context) {
    return PositionedDirectional(
      top: MediaQuery.viewPaddingOf(context).top + 8,
      start: 16,
      end: 16,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: Material(
            type: MaterialType.transparency,
            child: Dismissible(
              // Identity is what lets the swipe animate the card out rather
              // than snapping it — one of the few genuine uses for a key.
              key: const ValueKey('app_toast'),
              direction: DismissDirection.up,
              onDismissed: (_) => _removeNow(),
              child: AppToastCardWidget(
                message: widget.message,
                kind: widget.kind,
                duration: widget.kind.duration,
                onClose: _removeNow,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
