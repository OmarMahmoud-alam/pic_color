import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// The other formats, one row each; tapping a row copies it.
class PickerFormatsWidget extends StatelessWidget {
  const PickerFormatsWidget({
    super.key,
    required this.values,
    required this.onCopy,
  });

  final Map<ColorFormat, String> values;
  final ValueChanged<ColorFormat> onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: context.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (final entry in values.entries)
            InkWell(
              onTap: () => onCopy(entry.key),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Text(
                      entry.key.label,
                      style: context.textStyles.hint.copyWith(fontSize: 12),
                    ),
                    const Spacer(),
                    Text(
                      entry.value,
                      textDirection: TextDirection.ltr,
                      style: context.textStyles.body.copyWith(
                        color: context.colors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
