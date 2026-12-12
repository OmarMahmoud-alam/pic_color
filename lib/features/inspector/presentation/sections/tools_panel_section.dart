import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/tools_cubit.dart';
import 'package:pic_color/features/inspector/presentation/widgets/gradient_result_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/grid_controls_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/vision_controls_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// The tools card: which tool, its readout, capture again and ✕.
class ToolsPanelSection extends StatelessWidget {
  const ToolsPanelSection({super.key});

  @override
  Widget build(BuildContext context) {
    final inspector = context.read<InspectorCubit>();
    final cubit = context.read<ToolsCubit>();
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.border),
      ),
      child: BlocBuilder<ToolsCubit, ToolsState>(
        buildWhen: (previous, current) =>
            previous.tool != current.tool ||
            previous.gradient != current.gradient ||
            previous.gradientStatus != current.gradientStatus ||
            previous.boxes != current.boxes ||
            previous.lineEnd != current.lineEnd ||
            previous.gridStep != current.gridStep ||
            previous.gridOpacity != current.gridOpacity ||
            previous.copied != current.copied ||
            previous.vision != current.vision ||
            previous.probe != current.probe,
        builder: (context, state) {
          final gradient = state.shownGradient;
          final gap = state.gap;
          final line = state.line;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<ToolKind>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: ToolKind.gradient,
                          icon: const Icon(Icons.gradient_rounded),
                          tooltip: context.tr.toolsGradient,
                        ),
                        ButtonSegment(
                          value: ToolKind.ruler,
                          icon: const Icon(Icons.straighten_rounded),
                          tooltip: context.tr.toolsRuler,
                        ),
                        ButtonSegment(
                          value: ToolKind.grid,
                          icon: const Icon(Icons.grid_4x4_rounded),
                          tooltip: context.tr.toolsGrid,
                        ),
                        ButtonSegment(
                          value: ToolKind.vision,
                          icon: const Icon(Icons.visibility_outlined),
                          tooltip: context.tr.toolsVision,
                        ),
                      ],
                      selected: {state.tool},
                      onSelectionChanged: (tools) => cubit.setTool(tools.first),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: context.tr.inspectorCaptureAgain,
                    onPressed: inspector.requestCaptureAgain,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  IconButton(
                    tooltip: context.tr.inspectorClose,
                    onPressed: inspector.requestClose,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (state.tool == ToolKind.vision)
                VisionControlsWidget(
                  visions: [
                    for (final vision in ToolsState.visions)
                      (vision, ToolsState.visionKey(vision).tr(context)),
                  ],
                  selected: state.vision,
                  onSelected: cubit.setVision,
                  readout: switch (state.probeHexes) {
                    (final before, final after) => context.tr.toolsVisionProbe(
                      before,
                      after,
                    ),
                    null => context.tr.toolsVisionHint,
                  },
                )
              else if (state.tool == ToolKind.grid)
                GridControlsWidget(
                  steps: ToolsState.gridSteps,
                  step: state.gridStep,
                  opacity: state.gridOpacity,
                  opacityLabel: context.tr.toolsGridOpacity,
                  onStep: cubit.setGridStep,
                  onOpacity: cubit.setGridOpacity,
                )
              else if (gradient != null)
                GradientResultWidget(
                  gradient: gradient,
                  flutterLabel: context.tr.toolsCopyFlutter,
                  cssLabel: context.tr.toolsCopyCss,
                  onCopyFlutter: () =>
                      unawaited(cubit.copyGradient(css: false)),
                  onCopyCss: () => unawaited(cubit.copyGradient(css: true)),
                  copiedLabel: state.copied ? context.tr.toolsCopied : null,
                )
              else ...[
                Text(state.hintKey.tr(context), style: context.textStyles.hint),
                for (final (index, size) in state.boxSizes.indexed)
                  Text(
                    context.tr.toolsElement('${index + 1}', size),
                    style: context.textStyles.body,
                  ),
                if (gap != null)
                  Text(
                    context.tr.toolsGap(gap.$1, gap.$2),
                    style: context.textStyles.body,
                  ),
                if (line != null)
                  Text(
                    context.tr.toolsLine(line.$1, line.$2, line.$3),
                    style: context.textStyles.body,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
