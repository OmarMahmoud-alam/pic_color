import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// One choice out of a few, as chips (format, size, language).
class SettingsChoiceChipsWidget<T> extends StatelessWidget {
  const SettingsChoiceChipsWidget({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.ltrLabels = false,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  /// Codes such as `HEX` read left to right in both languages.
  final bool ltrLabels;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final value in values)
            ChoiceChip(
              label: Text(
                labelOf(value),
                textDirection: ltrLabels ? TextDirection.ltr : null,
              ),
              selected: value == selected,
              showCheckmark: false,
              onSelected: (_) => onSelected(value),
              selectedColor: context.colors.textPrimary,
              backgroundColor: context.colors.surfaceMuted,
              side: BorderSide.none,
              shape: const StadiumBorder(),
              labelStyle: context.textStyles.label.copyWith(
                color: value == selected
                    ? context.colors.background
                    : context.colors.textPrimary,
              ),
            ),
        ],
      ),
    );
  }
}
