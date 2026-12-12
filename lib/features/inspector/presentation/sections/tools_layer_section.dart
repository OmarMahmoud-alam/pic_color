import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/tools_cubit.dart';
import 'package:pic_color/features/inspector/presentation/widgets/tools_painter.dart';

/// Touches on the frame and what the active tool draws there.
class ToolsLayerSection extends StatelessWidget {
  const ToolsLayerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ToolsCubit>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        (double, double) fraction(Offset point) =>
            (point.dx / width, point.dy / height);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final (fx, fy) = fraction(details.localPosition);
            unawaited(cubit.measureAt(fx, fy));
          },
          onPanStart: (details) {
            final (fx, fy) = fraction(details.localPosition);
            cubit.startLine(fx, fy);
          },
          onPanUpdate: (details) {
            final (fx, fy) = fraction(details.localPosition);
            cubit.moveLine(fx, fy);
          },
          onPanEnd: (_) => unawaited(cubit.endLine()),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const _VisionFrame(),
              BlocBuilder<ToolsCubit, ToolsState>(
                buildWhen: (previous, current) =>
                    previous.tool != current.tool ||
                    previous.lineStart != current.lineStart ||
                    previous.lineEnd != current.lineEnd ||
                    previous.gradient != current.gradient ||
                    previous.gradientStatus != current.gradientStatus ||
                    previous.boxes != current.boxes ||
                    previous.gridStep != current.gridStep ||
                    previous.gridOpacity != current.gridOpacity,
                builder: (context, state) => CustomPaint(
                  size: Size.infinite,
                  painter: ToolsPainter(
                    scale: width / state.frameWidth,
                    ink: Colors.white,
                    halo: context.colors.background,
                    gridPixels: state.tool == ToolKind.grid
                        ? state.gridPixels
                        : null,
                    gridOpacity: state.gridOpacity,
                    lineStart: state.tool == ToolKind.grid
                        ? null
                        : state.lineStart,
                    lineEnd: state.tool == ToolKind.grid ? null : state.lineEnd,
                    stops: state.shownGradient?.stops ?? const [],
                    boxes: state.boxes,
                    boxLabels: state.boxSizes,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The frozen frame again, through the vision filter (F25), over the
/// plain one. Nothing while another tool is active.
class _VisionFrame extends StatelessWidget {
  const _VisionFrame();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ToolsCubit, ToolsState>(
      buildWhen: (previous, current) =>
          previous.tool != current.tool || previous.vision != current.vision,
      builder: (context, tools) {
        if (tools.tool != ToolKind.vision) return const SizedBox.shrink();
        return BlocBuilder<InspectorCubit, InspectorState>(
          buildWhen: (previous, current) => previous.image != current.image,
          builder: (context, inspector) {
            final image = inspector.image;
            if (image == null) return const SizedBox.shrink();
            return ColorFiltered(
              colorFilter: ColorFilter.matrix(tools.vision.filterMatrix),
              child: RawImage(image: image, fit: BoxFit.fill),
            );
          },
        );
      },
    );
  }
}
