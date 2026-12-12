import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/inspector/presentation/cubit/contrast_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/picker_cubit.dart';
import 'package:pic_color/features/inspector/presentation/sections/mode_bar_section.dart';
import 'package:pic_color/features/inspector/presentation/widgets/contrast_panel_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/picker_panel_widget.dart';

/// The mode bar and the picker card, on opposite edges. They swap edges
/// while the finger works in the lower part, so the card never covers it.
class PickerControlsSection extends StatelessWidget {
  const PickerControlsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final inspector = context.read<InspectorCubit>();
    final picker = context.read<PickerCubit>();
    final contrast = context.read<ContrastCubit>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: BlocBuilder<ContrastCubit, ContrastState>(
          buildWhen: (previous, current) =>
              previous.text != current.text ||
              previous.copyCount != current.copyCount,
          builder: (context, check) => BlocBuilder<PickerCubit, PickerState>(
            builder: (context, state) {
              final panel = check.isActive
                  ? ContrastPanelWidget(
                      state: check,
                      background: state.color,
                      onCopy: (color) => unawaited(contrast.copy(color)),
                      onUseCurrent: () => contrast.swap(state.color),
                      onClose: contrast.stop,
                    )
                  : PickerPanelWidget(
                      state: state,
                      onNextFormat: picker.nextFormat,
                      onCopy: picker.copy,
                      onNudge: picker.nudge,
                      onSave: picker.save,
                      onCaptureAgain: inspector.requestCaptureAgain,
                      onClose: inspector.requestClose,
                      onCheckContrast: () => contrast.start(state.color),
                    );
              const bar = ModeBarSection();
              return Column(
                children: state.panelOnTop
                    ? [panel, const Spacer(), bar]
                    : [bar, const Spacer(), panel],
              );
            },
          ),
        ),
      ),
    );
  }
}
