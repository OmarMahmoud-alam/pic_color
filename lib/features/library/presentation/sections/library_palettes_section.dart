import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/common/pagination/pagination.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/export/router/export_names.dart';
import 'package:pic_color/features/library/presentation/cubit/library_cubit.dart';
import 'package:pic_color/features/theme_diff/router/theme_diff_names.dart';
import 'package:pic_color/features/library/presentation/widgets/color_actions_sheet_widget.dart';
import 'package:pic_color/features/library/presentation/widgets/palette_actions_sheet_widget.dart';
import 'package:pic_color/features/library/presentation/widgets/palette_card_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// Saved palettes, two per row (F06 in the library).
class LibraryPalettesSection extends StatelessWidget {
  const LibraryPalettesSection({super.key});

  Future<void> _openActions(BuildContext context, SavedPalette palette) async {
    final cubit = context.read<LibraryCubit>();
    final action = await showModalBottomSheet<ColorAction>(
      context: context,
      useRootNavigator: true,
      backgroundColor: context.colors.surface,
      builder: (_) => PaletteActionsSheetWidget(palette: palette),
    );
    if (!context.mounted) return;
    switch (action) {
      case ColorAction.export:
        await context.push(ExportRouterNames.palette(palette.id));
      case ColorAction.copy:
        return cubit.copyPalette(palette);
      case ColorAction.share:
        return cubit.sharePalette(palette);
      case ColorAction.pin:
        return cubit.pinPalette(palette);
      case ColorAction.compare:
        await context.push(ThemeDiffRouterNames.compare(palette.id));
      case ColorAction.delete:
        return cubit.deletePalette(palette);
      case ColorAction.note ||
          ColorAction.details ||
          ColorAction.collections ||
          null:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LibraryCubit>();
    return BlocBuilder<LibraryCubit, LibraryState>(
      buildWhen: (previous, current) =>
          previous.palettes != current.palettes ||
          previous.palettesStatus != current.palettesStatus,
      builder: (context, state) {
        if (state.palettesStatus.isLoading && state.palettes.isEmpty) {
          return const AppPagedFirstPageLoading();
        }
        if (state.palettes.isEmpty) {
          return AppPagedEmpty(
            icon: Icons.view_week_outlined,
            title: context.tr.libraryPalettesEmptyTitle,
            message: context.tr.libraryPalettesEmptyMessage,
          );
        }
        return RefreshIndicator(
          onRefresh: cubit.loadPalettes,
          child: GridView.builder(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.25,
            ),
            itemCount: state.palettes.length,
            itemBuilder: (context, index) => PaletteCardWidget(
              palette: state.palettes[index],
              onTap: () =>
                  unawaited(_openActions(context, state.palettes[index])),
            ),
          ),
        );
      },
    );
  }
}
