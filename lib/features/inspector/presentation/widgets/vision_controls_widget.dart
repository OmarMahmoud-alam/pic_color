import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// Which deficiency to simulate, and the tapped color before → after.
class VisionControlsWidget extends StatelessWidget {
  const VisionControlsWidget({
    super.key,
    required this.visions,
    required this.selected,
    required this.onSelected,
    required this.readout,
  });

  final List<(ColorVision, String)> visions;
  final ColorVision selected;
  final ValueChanged<ColorVision> onSelected;
  final String readout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (vision, label) in visions)
              ChoiceChip(
                label: Text(label),
                selected: vision == selected,
                onSelected: (_) => onSelected(vision),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(readout, style: context.textStyles.body),
      ],
    );
  }
}
