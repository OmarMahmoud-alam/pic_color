import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/common/pagination/pagination.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/collections/router/collections_names.dart';
import 'package:pic_color/features/color_details/router/color_details_names.dart';
import 'package:pic_color/features/library/presentation/cubit/library_cubit.dart';
import 'package:pic_color/features/library/presentation/widgets/color_actions_sheet_widget.dart';
import 'package:pic_color/features/library/presentation/widgets/note_dialog_widget.dart';
import 'package:pic_color/features/library/presentation/widgets/saved_color_item_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// Saved colors, 50 a page (F05).
class LibraryColorsSection extends StatelessWidget {
  const LibraryColorsSection({super.key});

  Future<void> _openActions(BuildContext context, SavedColor color) async {
    final cubit = context.read<LibraryCubit>();
    final action = await showModalBottomSheet<ColorAction>(
      context: context,
      useRootNavigator: true,
      backgroundColor: context.colors.surface,
      builder: (_) =>
          ColorActionsSheetWidget(value: cubit.state.valueOf(color)),
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case ColorAction.details:
        await context.push(ColorDetailsRouterNames.location(color.color));
      case ColorAction.collections:
        await context.push(CollectionsRouterNames.assign(color.id));
      case ColorAction.export || ColorAction.pin || ColorAction.compare:
        return;
      case ColorAction.copy:
        return cubit.copy(color);
      case ColorAction.share:
        return cubit.share(color);
      case ColorAction.delete:
        return cubit.delete(color);
      case ColorAction.note:
        final note = await showDialog<String>(
          context: context,
          builder: (_) => NoteDialogWidget(initial: color.note),
        );
        if (note != null) await cubit.updateNote(color, note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LibraryCubit>();
    return BlocBuilder<LibraryCubit, LibraryState>(
      buildWhen: (previous, current) =>
          previous.colors != current.colors ||
          previous.format != current.format,
      builder: (context, state) => AppPagedListView<SavedColor>(
        state: state.colors,
        fetchNextPage: () => unawaited(cubit.fetchNextPage()),
        onRefresh: cubit.refresh,
        padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        emptyIcon: Icons.palette_outlined,
        emptyTitle: state.emptyTitleKey.tr(context),
        emptyMessage: state.emptyMessageKey?.tr(context),
        itemBuilder: (context, color, index) => SavedColorItemWidget(
          color: color,
          value: state.valueOf(color),
          startsGroup: state.startsGroup(index),
          groupByApp: state.grouping == LibraryGrouping.app,
          onTap: () => unawaited(_openActions(context, color)),
          onFavorite: () => unawaited(cubit.toggleFavorite(color)),
        ),
      ),
    );
  }
}
