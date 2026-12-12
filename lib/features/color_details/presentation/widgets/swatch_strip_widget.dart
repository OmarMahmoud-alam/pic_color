import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// Colors side by side; each one is a tap target. [marked] gets a ring
/// (the color itself among its shades).
class SwatchStripWidget extends StatelessWidget {
  const SwatchStripWidget({
    super.key,
    required this.colors,
    required this.onTap,
    this.marked,
    this.height = 44,
  });

  final List<ArgbColor> colors;
  final ValueChanged<ArgbColor> onTap;
  final int? marked;
  final double height;

  @override
  Widget build(BuildContext context) {
    // Ink paints on the nearest Material: give it one above the card,
    // or the swatches end up drawn behind it.
    return SizedBox(
      height: height,
      child: Material(
        type: MaterialType.transparency,
        child: Directionality(
          // Shades read light → dark left to right in both languages.
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              for (var i = 0; i < colors.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 2,
                    ),
                    child: Semantics(
                      button: true,
                      label: ColorFormatter.hex(colors[i]),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => onTap(colors[i]),
                        child: Ink(
                          decoration: BoxDecoration(
                            color: Color(colors[i].value),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: i == marked
                                  ? context.colors.textPrimary
                                  : context.colors.border,
                              width: i == marked ? 2.5 : 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
