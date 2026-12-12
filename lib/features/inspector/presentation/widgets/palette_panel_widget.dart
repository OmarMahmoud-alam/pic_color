import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/widgets/app_primary_button.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/presentation/cubit/palette_cubit.dart';
import 'package:pic_color/core/common/widgets/palette_strip_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/palette_scope_chips_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/palette_swatch_row_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// The palette card (F06): ✕ and capture again, the strip, the list and
/// "save palette".
class PalettePanelWidget extends StatelessWidget {
  const PalettePanelWidget({
    super.key,
    required this.state,
    required this.onCopy,
    required this.onSaveSwatch,
    required this.onSavePalette,
    required this.onCaptureAgain,
    required this.onClose,
    required this.onShowAll,
    required this.onHighlight,
    this.litColor,
  });

  final PaletteState state;
  final ValueChanged<int> onCopy;
  final ValueChanged<int> onSaveSwatch;
  final VoidCallback onSavePalette;
  final VoidCallback onCaptureAgain;
  final VoidCallback onClose;
  final ValueChanged<bool> onShowAll;
  final ValueChanged<ArgbColor> onHighlight;

  /// The highlighted color, if any (F11).
  final ArgbColor? litColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        // Shorter while a color is lit, so the screen behind shows.
        maxHeight:
            MediaQuery.sizeOf(context).height * (litColor == null ? 0.62 : 0.4),
      ),
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr.paletteTitle,
                      style: context.textStyles.title,
                    ),
                    if (state.status.isSuccess)
                      Text(
                        context.tr.paletteCount(state.swatches.length),
                        style: context.textStyles.hint,
                      ),
                  ],
                ),
              ),
              IconButton.outlined(
                tooltip: context.tr.inspectorCaptureAgain,
                onPressed: onCaptureAgain,
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: context.tr.inspectorClose,
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 10),
          PaletteScopeChipsWidget(
            showAll: state.showAll,
            topCount: state.topCount,
            onShowAll: onShowAll,
          ),
          const SizedBox(height: 10),
          if (state.status.isLoading || state.status.isInitial)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 24),
              child: Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    context.tr.paletteLoading,
                    style: context.textStyles.hint,
                  ),
                ],
              ),
            )
          else if (state.status.isFailure)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 24),
              child: Text(
                context.tr.paletteFailed,
                textAlign: TextAlign.center,
                style: context.textStyles.hint,
              ),
            )
          else ...[
            PaletteStripWidget(swatches: state.swatches),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                primary: false,
                child: Column(
                  children: [
                    for (final (index, swatch) in state.swatches.indexed)
                      PaletteSwatchRowWidget(
                        color: swatch.color,
                        value: state.valueOf(swatch),
                        percent: state.percentOf(swatch),
                        copied: state.copiedIndex == index,
                        saved: state.savedSwatches.contains(index),
                        onCopy: () => onCopy(index),
                        onSave: () => onSaveSwatch(index),
                        lit: swatch.color == litColor,
                        onHighlight: () => onHighlight(swatch.color),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppPrimaryButton(
              label: state.isSaved
                  ? context.tr.paletteSaved
                  : context.tr.paletteSave,
              loading: state.saveStatus.isLoading,
              onPressed: state.canSave ? onSavePalette : null,
            ),
          ],
        ],
      ),
    );
  }
}
