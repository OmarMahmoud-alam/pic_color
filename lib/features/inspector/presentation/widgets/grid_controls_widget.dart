import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Grid size chips (dp) and the opacity slider (F23).
class GridControlsWidget extends StatelessWidget {
  const GridControlsWidget({
    super.key,
    required this.steps,
    required this.step,
    required this.opacity,
    required this.opacityLabel,
    required this.onStep,
    required this.onOpacity,
  });

  final List<int> steps;
  final int step;
  final double opacity;
  final String opacityLabel;
  final ValueChanged<int> onStep;
  final ValueChanged<double> onOpacity;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final value in steps)
              ChoiceChip(
                label: Text('\u2066$value dp\u2069'),
                selected: value == step,
                onSelected: (_) => onStep(value),
              ),
          ],
        ),
        Row(
          children: [
            Text(opacityLabel, style: context.textStyles.hint),
            Expanded(
              child: Slider(value: opacity, min: 0.1, onChanged: onOpacity),
            ),
          ],
        ),
      ],
    );
  }
}
