import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// "All colors" | "Top N" above the palette list.
class PaletteScopeChipsWidget extends StatelessWidget {
  const PaletteScopeChipsWidget({
    super.key,
    required this.showAll,
    required this.topCount,
    required this.onShowAll,
  });

  final bool showAll;
  final int topCount;
  final ValueChanged<bool> onShowAll;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        _ScopeChip(
          label: context.tr.paletteShowAll,
          selected: showAll,
          onTap: () => onShowAll(true),
        ),
        _ScopeChip(
          label: context.tr.paletteShowTop(topCount),
          selected: !showAll,
          onTap: () => onShowAll(false),
        ),
      ],
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: context.colors.textPrimary,
      backgroundColor: context.colors.surfaceMuted,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: context.textStyles.label.copyWith(
        color: selected
            ? context.colors.background
            : context.colors.textPrimary,
      ),
    );
  }
}
