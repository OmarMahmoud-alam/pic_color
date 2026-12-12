import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/domain/entities/pin_layout.dart';
import 'package:pic_color/features/inspector/presentation/cubit/highlight_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/pins_cubit.dart';
import 'package:pic_color/features/inspector/presentation/widgets/pin_lines_painter.dart';
import 'package:pic_color/features/inspector/presentation/widgets/pin_marker_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// The pins over the frozen frame, which fills the window 1:1, so a pin's
/// fraction of the frame is its fraction of this box.
class PinsLayerSection extends StatelessWidget {
  const PinsLayerSection({super.key});

  /// No two markers closer than this (F10).
  static const double minGap = 48;

  /// Room the mode bar takes under the top inset.
  static const double topCards = 92;

  /// Room the footer takes above the bottom inset, and the highlight bar
  /// above it when a color is lit.
  static const double bottomCards = 96;
  static const double highlightBar = 124;

  @override
  Widget build(BuildContext context) {
    final pins = context.read<PinsCubit>();
    final highlight = context.read<HighlightCubit>();
    return BlocBuilder<PinsCubit, PinsState>(
      buildWhen: (previous, current) =>
          previous.pins != current.pins ||
          previous.format != current.format ||
          previous.copiedIndex != current.copiedIndex,
      builder: (context, state) => BlocBuilder<HighlightCubit, HighlightState>(
        buildWhen: (previous, current) => previous.target != current.target,
        builder: (context, lit) => LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final insets = MediaQuery.paddingOf(context);
            final placed = PinLayout.spread(
              anchors: [
                for (final pin in state.pins) (pin.x * width, pin.y * height),
              ],
              minGap: minGap,
              width: width,
              height: height,
              top: insets.top + topCards,
              bottom:
                  height -
                  insets.bottom -
                  bottomCards -
                  (lit.isActive ? highlightBar : 0),
            );
            return Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: PinLinesPainter(
                        pins: placed,
                        color: context.colors.textPrimary,
                      ),
                    ),
                  ),
                ),
                for (final (index, pin) in state.pins.indexed)
                  // Screen pixels, not layout: the same in RTL, so
                  // `left` and not a directional start.
                  Positioned(
                    left: placed[index].x - 50,
                    top: placed[index].y - PinMarkerWidget.dotSize / 2,
                    width: 100,
                    child: PinMarkerWidget(
                      color: pin.color,
                      ring: state.ringOf(pin),
                      label: state.copiedIndex == index
                          ? context.tr.pinCopied
                          : state.valueOf(pin),
                      lit: lit.target == pin.color,
                      onTap: () => unawaited(highlight.select(pin.color)),
                      onLongPress: () => unawaited(pins.copy(index)),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
