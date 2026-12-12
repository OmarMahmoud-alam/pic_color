import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Shared pull-to-refresh wrapper, themed once for the whole app.
///
/// Wrap the scrolling region of a screen — not the header — so the spinner
/// drops into the white content sheet rather than over the purple header.
///
/// The [child] must contain a vertical scrollable, and that scrollable needs
/// [AlwaysScrollableScrollPhysics] so the pull gesture is still accepted when
/// the content is shorter than the viewport; [scrollable] builds exactly that
/// for the common case of a short, non-scrolling body.
///
/// Direction-safe: the gesture and the spinner are vertical, so nothing here
/// needs mirroring under RTL.
class AppRefreshIndicator extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: context.colors.primary,
      backgroundColor: context.colors.surface,
      strokeWidth: 2.5,
      // Clears the content sheet's rounded top corner so the spinner is not
      // clipped as it drops in.
      displacement: 32,
      child: child,
    );
  }

  /// Wraps [child] in a scroll view that always accepts the pull gesture,
  /// stretching it to at least the viewport height.
  ///
  /// Use for bodies that do not scroll on their own — empty states, error
  /// placeholders, short forms. Without this, a screen with little content
  /// has no scrollable for [RefreshIndicator] to attach to and the pull is
  /// silently ignored.
  static Widget scrollable({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        );
      },
    );
  }
}
