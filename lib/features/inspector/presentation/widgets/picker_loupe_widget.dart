import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/domain/services/loupe_placement.dart';
import 'package:pic_color/features/inspector/presentation/widgets/loupe_painter.dart';

/// The loupe (F03): a 120dp circle of magnified pixels above the finger,
/// the value under it, and a ring on the exact point being read.
class PickerLoupeWidget extends StatelessWidget {
  const PickerLoupeWidget({
    super.key,
    required this.point,
    required this.grid,
    required this.cells,
    required this.color,
    required this.value,
  });

  /// The picked pixel in logical pixels of this widget. Placed with physical
  /// `Positioned` on purpose: it is a point on the screen, not text flow.
  final Offset point;
  final List<ArgbColor?> grid;
  final int cells;
  final ArgbColor color;
  final String value;

  static const double _size = 120;
  static const double _gap = 44;
  static const double _ring = 18;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final spot = LoupePlacement.place(
      x: point.dx,
      y: point.dy,
      size: _size,
      gap: _gap,
      screenWidth: media.size.width,
      topLimit: media.padding.top,
    );
    final marker = Color(Contrast.bestTextOn(color.opaque).value);
    return Stack(
      children: [
        Positioned(
          left: point.dx - _ring / 2,
          top: point.dy - _ring / 2,
          child: IgnorePointer(
            child: Container(
              width: _ring,
              height: _ring,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x99000000), blurRadius: 4),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: spot.left,
          top: spot.top,
          child: IgnorePointer(
            child: Column(
              children: [
                Container(
                  width: _size,
                  height: _size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Color(0x66000000), blurRadius: 16),
                    ],
                  ),
                  child: ClipOval(
                    child: CustomPaint(
                      painter: LoupePainter(
                        grid: grid,
                        cells: cells,
                        empty: context.colors.background,
                        gridLine: const Color(0x33FFFFFF),
                        marker: marker,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: context.colors.border),
                  ),
                  child: Text(
                    value,
                    textDirection: TextDirection.ltr,
                    style: context.textStyles.label.copyWith(
                      color: context.colors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
