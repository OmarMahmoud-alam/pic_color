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
