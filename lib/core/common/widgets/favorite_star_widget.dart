import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// The ⭐ on a color row.
class FavoriteStarWidget extends StatelessWidget {
  const FavoriteStarWidget({
    super.key,
    required this.isFavorite,
    required this.tooltip,
    required this.onPressed,
  });

  final bool isFavorite;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(
        isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
        color: isFavorite ? context.colors.warning : context.colors.textHint,
      ),
    );
  }
}
