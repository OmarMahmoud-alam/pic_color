import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/library/presentation/cubit/library_cubit.dart';
import 'package:pic_color/translate/translate.dart';

/// الكل / المفضلة / باليتات / السجل.
class LibraryFilterChipsWidget extends StatelessWidget {
  const LibraryFilterChipsWidget({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final LibraryFilter selected;
  final ValueChanged<LibraryFilter> onSelected;

  String _label(BuildContext context, LibraryFilter filter) => switch (filter) {
    LibraryFilter.all => context.tr.libraryAll,
    LibraryFilter.favorites => context.tr.libraryFavorites,
    LibraryFilter.palettes => context.tr.libraryPalettes,
    LibraryFilter.history => context.tr.libraryHistory,
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final filter in LibraryFilter.values) ...[
            ChoiceChip(
              label: Text(_label(context, filter)),
              selected: filter == selected,
              showCheckmark: false,
              onSelected: (_) => onSelected(filter),
              selectedColor: context.colors.textPrimary,
              backgroundColor: context.colors.surface,
              side: BorderSide.none,
              shape: const StadiumBorder(),
              labelStyle: context.textStyles.label.copyWith(
                color: filter == selected
                    ? context.colors.background
                    : context.colors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
