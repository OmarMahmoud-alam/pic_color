import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Which of the two "the screen has no content" situations a placeholder is
/// showing.
///
/// The distinction is deliberate and must never be collapsed: an [empty]
/// screen is a normal, calm, on-brand state the provider caused (no orders
/// yet) and there is nothing to fix; a [failure] screen means the request
/// itself broke and the provider can act on it (retry). Same layout, opposite
/// reading — so they get different colors, glyphs and copy.
enum AppPlaceholderKind {
  /// The request succeeded and came back with nothing.
  empty,

  /// The request failed — never used for a merely empty list.
  failure,
}

extension AppPlaceholderKindX on AppPlaceholderKind {
  /// Color of the glyph and the retry pill's label. The emblem behind it is
  /// the same color at low opacity, so the whole placeholder reads as one
  /// quiet accent rather than a stack of decorations.
  Color accent(BuildContext context) => switch (this) {
    AppPlaceholderKind.empty => context.colors.primary,
    AppPlaceholderKind.failure => context.colors.error,
  };

  /// Glyph used when the caller has nothing more specific to show.
  IconData get defaultIcon => switch (this) {
    AppPlaceholderKind.empty => Icons.inbox_rounded,
    AppPlaceholderKind.failure => Icons.cloud_off_rounded,
  };
}
