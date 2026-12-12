import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/inspector/presentation/cubit/highlight_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/palette_cubit.dart';
import 'package:pic_color/features/inspector/presentation/sections/highlight_bar_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/mode_bar_section.dart';
import 'package:pic_color/features/inspector/presentation/widgets/palette_panel_widget.dart';

/// Palette mode: the bar on top, the palette card at the bottom. Its
/// provider is lazy, so the first read here is what starts the extraction.
class PaletteModeSection extends StatelessWidget {
  const PaletteModeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final inspector = context.read<InspectorCubit>();
    final palette = context.read<PaletteCubit>();
    final highlight = context.read<HighlightCubit>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Column(
          children: [
            const ModeBarSection(),
            const SizedBox(height: 8),
            const HighlightBarSection(),
            const Spacer(),
            BlocBuilder<HighlightCubit, HighlightState>(
              buildWhen: (previous, current) =>
                  previous.target != current.target,
              builder: (context, lit) =>
                  BlocBuilder<PaletteCubit, PaletteState>(
                    builder: (context, state) => PalettePanelWidget(
                      litColor: lit.target,
                      onHighlight: (color) =>
                          unawaited(highlight.select(color)),
                      state: state,
                      onCopy: (index) => unawaited(palette.copy(index)),
                      onSaveSwatch: (index) =>
                          unawaited(palette.saveSwatch(index)),
                      onSavePalette: () => unawaited(palette.savePalette()),
                      onCaptureAgain: inspector.requestCaptureAgain,
                      onClose: inspector.requestClose,
                      onShowAll: (all) =>
                          unawaited(palette.setShowAll(all: all)),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
