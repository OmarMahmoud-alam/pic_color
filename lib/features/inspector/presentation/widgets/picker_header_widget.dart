import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/presentation/widgets/inspector_icon_button_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// Swatch, the value in the chosen format (tap to change it) and the pixel,
/// with capture-again and close at the end (FigCraft O2).
class PickerHeaderWidget extends StatelessWidget {
  const PickerHeaderWidget({
    super.key,
    required this.color,
    required this.value,
    required this.x,
    required this.y,
    required this.onValueTap,
    required this.onCaptureAgain,
    required this.onClose,
  });

  final ArgbColor color;
  final String value;
  final int x;
  final int y;
  final VoidCallback onValueTap;
  final VoidCallback onCaptureAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Color(color.opaque.value),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.colors.border),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Tooltip(
            message: context.tr.pickerFormatHint,
            child: InkWell(
              onTap: onValueTap,
              borderRadius: BorderRadius.circular(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      value,
                      textDirection: TextDirection.ltr,
                      style: context.textStyles.title.copyWith(
                        fontSize: 24,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Text(
                    context.tr.pickerPosition(x, y),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.hint.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        InspectorIconButtonWidget(
          icon: Icons.refresh_rounded,
          tooltip: context.tr.inspectorCaptureAgain,
          onPressed: onCaptureAgain,
        ),
        const SizedBox(width: 8),
        InspectorIconButtonWidget(
          icon: Icons.close_rounded,
          tooltip: context.tr.inspectorClose,
          onPressed: onClose,
        ),
      ],
    );
  }
}
