import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// One bar, each color as wide as its share of the screen (F06).
class PaletteStripWidget extends StatelessWidget {
  const PaletteStripWidget({
    super.key,
    required this.swatches,
    this.height = 44,
  });

  final List<PaletteSwatch> swatches;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: context.colors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          // The strip reads the same in both directions, like the screen.
          textDirection: TextDirection.ltr,
          // A childless ColoredBox is as small as allowed: give it the height.
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final swatch in swatches)
              Expanded(
                // At least 4%, so a thin color is still seen.
                flex: (swatch.share * 1000).round().clamp(40, 1000),
                child: ColoredBox(color: Color(swatch.color.opaque.value)),
              ),
          ],
        ),
      ),
    );
  }
}
