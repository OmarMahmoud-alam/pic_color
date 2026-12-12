import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';

/// Paints the loupe grid: one square per pixel, a hairline grid, and a box
/// around the centre pixel (FigCraft O2). Outside-the-frame cells stay dark.
class LoupePainter extends CustomPainter {
  LoupePainter({
    required this.grid,
    required this.cells,
    required this.empty,
    required this.gridLine,
    required this.marker,
  });

  final List<ArgbColor?> grid;
  final int cells;
  final Color empty;
  final Color gridLine;
  final Color marker;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / cells;
    final fill = Paint();
    for (var row = 0; row < cells; row++) {
      for (var column = 0; column < cells; column++) {
        final color = grid[row * cells + column];
        fill.color = color == null ? empty : Color(color.opaque.value);
        canvas.drawRect(
          Rect.fromLTWH(column * cell, row * cell, cell + 0.5, cell + 0.5),
          fill,
        );
      }
    }
    final line = Paint()
      ..color = gridLine
      ..strokeWidth = 0.5;
    for (var i = 1; i < cells; i++) {
      canvas
        ..drawLine(Offset(i * cell, 0), Offset(i * cell, size.height), line)
        ..drawLine(Offset(0, i * cell), Offset(size.width, i * cell), line);
    }
    final centre = cells ~/ 2 * cell;
    canvas.drawRect(
      Rect.fromLTWH(centre, centre, cell, cell),
      Paint()
        ..color = marker
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(LoupePainter oldDelegate) =>
      oldDelegate.grid != grid || oldDelegate.marker != marker;
}
