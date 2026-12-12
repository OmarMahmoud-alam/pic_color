import 'package:flutter/animation.dart';

/// Central motion tokens for the whole app — durations, curves and the
/// stagger step used by entrance animations.
///
/// Every animation in the app reads its timing from here instead of
/// hardcoding magic millisecond values, exactly like colors and text
/// styles are read from the theme. Keeping one scale is what makes the
/// motion feel like a single system rather than a pile of one-off tweaks.
class AppMotion {
  const AppMotion._();

  /// Micro-interactions: press feedback, icon tint swaps.
  static const Duration fast = Duration(milliseconds: 180);

  /// Standard UI transitions: content swaps, expand/collapse.
  static const Duration medium = Duration(milliseconds: 320);

  /// Entrance animations for a whole block of content.
  static const Duration slow = Duration(milliseconds: 480);

  /// One full pass of the skeleton shimmer sweep.
  static const Duration shimmer = Duration(milliseconds: 1400);

  /// One full cycle of the chevron trail "chase" inside action buttons.
  static const Duration chevronTrail = Duration(milliseconds: 1500);

  /// How long a toast stays on screen before it retracts itself. Errors get
  /// [toastLong] because the provider has to actually read what broke.
  static const Duration toast = Duration(milliseconds: 3200);
  static const Duration toastLong = Duration(milliseconds: 4600);

  /// Route push transition length.
  static const Duration route = Duration(milliseconds: 380);

  /// Route pop transition length — slightly shorter than the push, so
  /// going back always feels quicker than going forward.
  static const Duration routeReverse = Duration(milliseconds: 280);

  /// How long a success state stays visible before navigating away.
  static const Duration successHold = Duration(milliseconds: 1200);

  /// Delay added per item when staggering a list or column entrance.
  static const Duration stagger = Duration(milliseconds: 70);

  /// Caps how far a staggered entrance can be pushed back. Without this,
  /// the tail of a long list would wait seconds before appearing.
  static const int maxStaggerSteps = 6;

  /// Decelerating curve for anything entering the screen.
  static const Curve enter = Curves.easeOutCubic;

  /// Accelerating curve for anything leaving the screen.
  static const Curve exit = Curves.easeInCubic;

  /// Material-3 "emphasized" easing — used by route transitions where the
  /// movement is large enough to deserve a snappier start.
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  /// Symmetric curve for looping/reversible animations (shimmer, chevrons).
  static const Curve gentle = Curves.easeInOutCubic;

  /// Delay for the item at [index] in a staggered entrance, clamped by
  /// [maxStaggerSteps] so late items never feel stuck.
  static Duration staggerFor(int index) {
    final steps = index < 0
        ? 0
        : (index > maxStaggerSteps ? maxStaggerSteps : index);
    return stagger * steps;
  }
}
