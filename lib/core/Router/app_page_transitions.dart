import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/animation/app_motion.dart';

/// The app's route transitions, as three named intents rather than three
/// arbitrary effects. Every feature router builds its pages through this
/// class so navigation feels consistent wherever the user goes.
///
/// * [forward] — going one level deeper (login to OTP, a list to its
///   details). The new page travels along the reading axis, mirrored under
///   RTL so "forward" always means forward to the user.
/// * [fadeThrough] — switching between sibling destinations that are not
///   above or below each other (the bottom-nav tabs). Nothing slides
///   sideways, because nothing moved in the hierarchy.
/// * [rise] — a page that behaves like a sheet over the current one
///   (editing a profile). It comes up from the bottom.
///
/// The type parameter is what the route can be popped with, so screens that
/// return a value (`context.push<String>(...)`) keep working.
class AppPageTransitions {
  const AppPageTransitions._();

  /// Hierarchical push: slide along the reading axis plus a fade.
  static Page<T> forward<T>(GoRouterState state, Widget child) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      transitionDuration: AppMotion.route,
      reverseTransitionDuration: AppMotion.routeReverse,
      transitionsBuilder: _forwardTransition,
      child: child,
    );
  }

  /// Lateral move between sibling destinations: fade with a hair of scale.
  static Page<T> fadeThrough<T>(GoRouterState state, Widget child) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      transitionDuration: AppMotion.route,
      reverseTransitionDuration: AppMotion.routeReverse,
      transitionsBuilder: _fadeThroughTransition,
      child: child,
    );
  }

  /// Sheet-like entry: the page rises from the bottom edge.
  static Page<T> rise<T>(GoRouterState state, Widget child) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      transitionDuration: AppMotion.route,
      reverseTransitionDuration: AppMotion.routeReverse,
      transitionsBuilder: _riseTransition,
      child: child,
    );
  }

  /// The incoming page slides in from the trailing edge while the page it
  /// covers drifts a shorter distance the other way and dims — the classic
  /// depth cue, so a push never looks like a swap.
  static Widget _forwardTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Under RTL the reading axis runs the other way, so "deeper into the
    // app" enters from the physical left instead of the right.
    final sign = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;

    final enter = Tween<Offset>(
      begin: Offset(sign * 0.22, 0),
      end: Offset.zero,
    ).chain(CurveTween(curve: AppMotion.emphasized)).animate(animation);

    final leave = Tween<Offset>(begin: Offset.zero, end: Offset(sign * -0.1, 0))
        .chain(CurveTween(curve: AppMotion.emphasized))
        .animate(secondaryAnimation);

    return SlideTransition(
      position: leave,
      child: SlideTransition(
        position: enter,
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.7, curve: AppMotion.enter),
          ),
          child: child,
        ),
      ),
    );
  }

  /// Outgoing content fades out first, incoming fades in after — they never
  /// cross-dissolve on top of each other, which is what keeps a tab switch
  /// from looking muddy.
  static Widget _fadeThroughTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final fade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.35, 1, curve: AppMotion.enter),
    );

    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.97, end: 1).animate(fade),
        child: child,
      ),
    );
  }

  /// Rises from the bottom edge and fades in, the way a sheet would.
  static Widget _riseTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final position = Tween<Offset>(
      begin: const Offset(0, 0.16),
      end: Offset.zero,
    ).chain(CurveTween(curve: AppMotion.emphasized)).animate(animation);

    return SlideTransition(
      position: position,
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: const Interval(0, 0.7, curve: AppMotion.enter),
        ),
        child: child,
      ),
    );
  }
}
