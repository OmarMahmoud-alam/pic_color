import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// A single grey placeholder block in a loading skeleton.
///
/// Deliberately dumb: it only paints a rounded rectangle. The animation
/// comes from the [AppShimmer] that wraps the skeleton subtree, so adding
/// more boxes never adds more controllers.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double? radius;

  const SkeletonBox({super.key, this.width, this.height, this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.border,
        borderRadius: BorderRadius.circular(radius ?? 8),
      ),
    );
  }
}

/// A placeholder for a line of text. [widthFactor] sizes it against the
/// available width, which is what makes a stack of lines read as a
/// paragraph rather than as identical bars.
class SkeletonLine extends StatelessWidget {
  final double? width;
  final double? widthFactor;
  final double? height;

  const SkeletonLine({super.key, this.width, this.widthFactor, this.height});

  @override
  Widget build(BuildContext context) {
    final line = SkeletonBox(width: width, height: height ?? 12, radius: 4);

    if (widthFactor == null) return line;

    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: line,
    );
  }
}

/// A placeholder for a circular element — avatars, icon chips, badges.
class SkeletonCircle extends StatelessWidget {
  final double size;

  const SkeletonCircle({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.colors.border,
        shape: BoxShape.circle,
      ),
    );
  }
}
