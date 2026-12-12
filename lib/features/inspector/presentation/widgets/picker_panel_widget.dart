import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/widgets/app_primary_button.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/presentation/cubit/picker_cubit.dart';
import 'package:pic_color/features/inspector/presentation/widgets/contrast_chip_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/nudge_pad_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/picker_formats_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/picker_header_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/save_pick_button_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// The picked color's card (FigCraft O2): value, other formats, contrast,
/// fine arrows and copy.
class PickerPanelWidget extends StatelessWidget {
  const PickerPanelWidget({
    super.key,
    required this.state,
    required this.onNextFormat,
    required this.onCopy,
    required this.onNudge,
    required this.onSave,
    required this.onCaptureAgain,
    required this.onClose,
    required this.onCheckContrast,
  });

  final PickerState state;
  final VoidCallback onNextFormat;

  /// Null copies the chosen format.
  final ValueChanged<ColorFormat?> onCopy;
  final void Function(int dx, int dy) onNudge;
  final VoidCallback onSave;
  final VoidCallback onCaptureAgain;
  final VoidCallback onClose;
  final VoidCallback onCheckContrast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PickerHeaderWidget(
            color: state.color,
            value: state.value,
            x: state.x,
            y: state.y,
            onValueTap: onNextFormat,
            onCaptureAgain: onCaptureAgain,
            onClose: onClose,
          ),
          const SizedBox(height: 12),
          PickerFormatsWidget(
            values: {
              for (final format in state.otherFormats)
                format: state.valueIn(format),
            },
            onCopy: onCopy,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onCheckContrast,
                icon: const Icon(Icons.contrast_rounded, size: 18),
                label: Text(context.tr.contrastOpen),
              ),
              const Spacer(),
              ContrastChipWidget(
                label: context.tr.pickerOnWhite,
                ratio: state.onWhite.ratio,
                grade: PickerState.gradeOf(state.onWhite),
              ),
              const SizedBox(width: 8),
              ContrastChipWidget(
                label: context.tr.pickerOnBlack,
                ratio: state.onBlack.ratio,
                grade: PickerState.gradeOf(state.onBlack),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              NudgePadWidget(onNudge: onNudge),
              const SizedBox(width: 4),
              SavePickButtonWidget(status: state.saveStatus, onPressed: onSave),
              const SizedBox(width: 8),
              Expanded(
                child: AppPrimaryButton(
                  label: state.justCopied
                      ? context.tr.pickerCopied
                      : context.tr.pickerCopy,
                  height: 48,
                  onPressed: () => onCopy(null),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
