import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/features/library/presentation/cubit/library_cubit.dart';
import 'package:pic_color/features/library/presentation/widgets/library_filter_chips_widget.dart';
import 'package:pic_color/features/library/presentation/widgets/library_search_bar_widget.dart';

/// The filter chips, plus search and grouping while colors are shown.
class LibraryHeaderSection extends StatelessWidget {
  const LibraryHeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LibraryCubit>();
    return BlocBuilder<LibraryCubit, LibraryState>(
      buildWhen: (previous, current) =>
          previous.filter != current.filter ||
          previous.grouping != current.grouping,
      builder: (context, state) => Column(
        children: [
          LibraryFilterChipsWidget(
            selected: state.filter,
            onSelected: (filter) => unawaited(cubit.setFilter(filter)),
          ),
          if (state.showsColors) ...[
            const SizedBox(height: 12),
            LibrarySearchBarWidget(
              onChanged: (query) => unawaited(cubit.search(query)),
              groupByApp: state.grouping == LibraryGrouping.app,
              onToggleGrouping: () => unawaited(cubit.toggleGrouping()),
            ),
          ],
        ],
      ),
    );
  }
}
