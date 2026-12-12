import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/widgets/palette_strip_widget.dart';
import 'package:pic_color/core/common/widgets/titled_group_widget.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/core/utils/date_time_x.dart';
import 'package:pic_color/features/theme_diff/presentation/cubit/theme_diff_cubit.dart';
import 'package:pic_color/features/theme_diff/presentation/widgets/diff_row_widget.dart';
import 'package:pic_color/translate/translate.dart';

class ThemeDiffBodySection extends StatelessWidget {
  const ThemeDiffBodySection({super.key});

  /// "v8.1.0 · 2 days ago", the version isolated so it stays LTR.
  static String _label(BuildContext context, SavedPalette palette) {
    final version = palette.sourceVersion;
    final name = version == null
        ? context.tr.diffNoVersion
        : '\u2066v$version\u2069';
    return '$name · ${palette.createdAt.relativeLabel(context)}';
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ThemeDiffCubit>();
    return BlocBuilder<ThemeDiffCubit, ThemeDiffState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.otherId != current.otherId,
      builder: (context, state) {
        switch (state.status) {
          case ThemeDiffStatus.loading:
            return const Center(child: CircularProgressIndicator());
          case ThemeDiffStatus.missing:
            return Center(
              child: Text(
                context.tr.diffMissing,
                style: context.textStyles.body,
              ),
            );
          case ThemeDiffStatus.ready:
        }
        final source = state.source!;
        final pair = state.ordered;
        return ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
          children: [
            Text(
              source.palette.sourceLabel ?? source.palette.sourcePackage ?? '',
              style: context.textStyles.title,
            ),
            Text(
              _label(context, source.palette),
              style: context.textStyles.hint,
            ),
            const SizedBox(height: 16),
            if (pair == null) ...[
              const SizedBox(height: 40),
              Icon(
                Icons.compare_arrows_rounded,
                size: 48,
                color: context.colors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                context.tr.diffEmpty,
                textAlign: TextAlign.center,
                style: context.textStyles.body,
              ),
              const SizedBox(height: 6),
              Text(
                context.tr.diffEmptyHint,
                textAlign: TextAlign.center,
                style: context.textStyles.hint,
              ),
            ] else ...[
              TitledGroupWidget(
                title: context.tr.diffAgainst,
                children: [
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final other in source.others)
                        ChoiceChip(
                          label: Text(_label(context, other)),
                          selected: other.id == state.otherId,
                          onSelected: (_) => cubit.select(other.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
              for (final palette in [pair.$1, pair.$2]) ...[
                Text(_label(context, palette), style: context.textStyles.hint),
                const SizedBox(height: 6),
                PaletteStripWidget(swatches: palette.swatches, height: 36),
                const SizedBox(height: 12),
              ],
              Text(
                context.tr.diffSummary(
                  state.countOf(DiffKind.changed),
                  state.countOf(DiffKind.added),
                  state.countOf(DiffKind.removed),
                  state.countOf(DiffKind.same),
                ),
                style: context.textStyles.body,
              ),
              const SizedBox(height: 8),
              for (final entry in state.entries)
                DiffRowWidget(
                  entry: entry,
                  kindLabel: ThemeDiffState.kindKey(entry.kind).tr(context),
                ),
            ],
          ],
        );
      },
    );
  }
}
