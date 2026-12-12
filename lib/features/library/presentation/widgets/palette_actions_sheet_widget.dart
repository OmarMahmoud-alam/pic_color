import 'package:flutter/material.dart';

import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/core/common/widgets/palette_strip_widget.dart';
import 'package:pic_color/features/library/presentation/widgets/color_actions_sheet_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// Export, pin to the widget, copy, share or delete a saved palette; pops
/// with the
/// [ColorAction].
class PaletteActionsSheetWidget extends StatelessWidget {
  const PaletteActionsSheetWidget({super.key, required this.palette});

  final SavedPalette palette;

  @override
  Widget build(BuildContext context) {
    Widget item(
      ColorAction action,
      IconData icon,
      String label, {
      Color? tone,
    }) => ListTile(
      leading: Icon(icon, color: tone ?? context.colors.textPrimary),
      title: Text(label, style: context.textStyles.body.copyWith(color: tone)),
      onTap: () => Navigator.of(context).pop(action),
    );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: PaletteStripWidget(swatches: palette.swatches),
          ),
          item(
            ColorAction.export,
            Icons.ios_share_rounded,
            context.tr.exportOpen,
          ),
          item(
            ColorAction.pin,
            palette.isFavorite ? Icons.widgets_rounded : Icons.widgets_outlined,
            palette.isFavorite
                ? context.tr.libraryUnpinWidget
                : context.tr.libraryPinWidget,
          ),
          // F34: only a palette saved from an app has versions.
          if (palette.sourcePackage != null &&
              !CapturedScreen.isPhoto(palette.sourcePackage))
            item(
              ColorAction.compare,
              Icons.compare_arrows_rounded,
              context.tr.diffOpen,
            ),
          item(ColorAction.copy, Icons.copy_rounded, context.tr.libraryCopy),
          item(ColorAction.share, Icons.share_rounded, context.tr.libraryShare),
          item(
            ColorAction.delete,
            Icons.delete_outline_rounded,
            context.tr.libraryDelete,
            tone: context.colors.error,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
