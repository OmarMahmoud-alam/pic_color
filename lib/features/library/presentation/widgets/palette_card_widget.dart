import 'package:flutter/material.dart';

import 'package:pic_color/core/common/source_name_x.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/core/common/widgets/palette_strip_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// A saved palette in the library (FigCraft 03 "باليتات محفوظة").
class PaletteCardWidget extends StatelessWidget {
  const PaletteCardWidget({
    super.key,
    required this.palette,
    required this.onTap,
  });

  final SavedPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PaletteStripWidget(
                  swatches: palette.swatches,
                  height: double.infinity,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                context.tr.libraryPaletteSubtitle(
                  context.sourceName(
                    package: palette.sourcePackage,
                    label: palette.sourceLabel,
                  ),
                  palette.swatches.length,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.label,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
