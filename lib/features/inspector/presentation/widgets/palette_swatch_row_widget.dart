import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// A swatch, its code and share; tap copies, the swatch lights the color
/// up on the screen (F11), the bookmark saves it alone.
class PaletteSwatchRowWidget extends StatelessWidget {
  const PaletteSwatchRowWidget({
    super.key,
    required this.color,
    required this.value,
    required this.percent,
    required this.copied,
    required this.saved,
    required this.onCopy,
    required this.onSave,
    required this.lit,
    required this.onHighlight,
  });

  final ArgbColor color;
  final String value;
  final String percent;
  final bool copied;
  final bool saved;
  final VoidCallback onCopy;
  final VoidCallback onSave;
  final bool lit;
  final VoidCallback onHighlight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onCopy,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 2),
        child: Row(
          children: [
            Tooltip(
              message: context.tr.paletteHighlight,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onHighlight,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(color.opaque.value),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: lit
                          ? context.colors.textPrimary
                          : context.colors.border,
                      width: lit ? 3 : 1,
                    ),
                  ),
                  child: Icon(
                    Icons.flare_rounded,
                    size: 16,
                    color: Color(
                      Contrast.bestTextOn(color).value,
                    ).withValues(alpha: 0.75),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  copied ? context.tr.pickerCopied : value,
                  textDirection: copied ? null : TextDirection.ltr,
                  style: context.textStyles.body,
                ),
              ),
            ),
            Text(percent, style: context.textStyles.hint),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: saved
                  ? context.tr.paletteSwatchSaved
                  : context.tr.paletteSaveSwatch,
              onPressed: saved ? null : onSave,
              icon: Icon(
                saved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
                size: 20,
                color: saved
                    ? context.colors.success
                    : context.colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
