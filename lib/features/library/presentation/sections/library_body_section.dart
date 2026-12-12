import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/library/presentation/cubit/library_cubit.dart';
import 'package:pic_color/features/library/presentation/sections/library_colors_section.dart';
import 'package:pic_color/features/library/presentation/sections/library_history_section.dart';
import 'package:pic_color/features/library/presentation/sections/library_palettes_section.dart';

/// The list for the selected chip.
class LibraryBodySection extends StatelessWidget {
  const LibraryBodySection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LibraryCubit, LibraryState>(
      buildWhen: (previous, current) => previous.filter != current.filter,
      builder: (context, state) => switch (state.filter) {
        LibraryFilter.all ||
        LibraryFilter.favorites => const LibraryColorsSection(),
        LibraryFilter.palettes => const LibraryPalettesSection(),
        LibraryFilter.history => const LibraryHistorySection(),
      },
    );
  }
}
