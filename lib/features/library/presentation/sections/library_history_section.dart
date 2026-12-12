import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/common/pagination/pagination.dart';
import 'package:pic_color/features/library/presentation/cubit/library_cubit.dart';
import 'package:pic_color/features/library/presentation/widgets/history_item_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// The last 50 picked colors (F09).
class LibraryHistorySection extends StatelessWidget {
  const LibraryHistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LibraryCubit>();
    return BlocBuilder<LibraryCubit, LibraryState>(
      buildWhen: (previous, current) =>
          previous.history != current.history ||
          previous.historyStatus != current.historyStatus ||
          previous.savedHistoryIds != current.savedHistoryIds,
      builder: (context, state) {
        if (state.historyStatus.isLoading && state.history.isEmpty) {
          return const AppPagedFirstPageLoading();
        }
        if (state.history.isEmpty) {
          return AppPagedEmpty(
            icon: Icons.history_rounded,
            title: context.tr.libraryHistoryEmptyTitle,
            message: context.tr.libraryHistoryEmptyMessage,
          );
        }
        return RefreshIndicator(
          onRefresh: cubit.loadHistory,
          child: ListView.separated(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
            itemCount: state.history.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final entry = state.history[index];
              return HistoryItemWidget(
                entry: entry,
                saved: state.savedHistoryIds.contains(entry.id),
                onSave: () => unawaited(cubit.saveFromHistory(entry)),
              );
            },
          ),
        );
      },
    );
  }
}
