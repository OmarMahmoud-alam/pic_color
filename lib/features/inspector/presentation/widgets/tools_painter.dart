import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';

/// Draws the tools over the frozen frame. Coordinates come in frame
/// pixels; the view shows the frame 1:1, so one [scale] maps both axes.
class ToolsPainter extends CustomPainter {
  const ToolsPainter({
    required this.scale,
    required this.ink,
    required this.halo,
    this.gridInk = const Color(0xFFFF2D78),
    this.gridPixels,
    this.gridOpacity = 0.35,
    this.lineStart,
    this.lineEnd,
    this.stops = const [],
    this.boxes = const [],
    this.boxLabels = const [],
  });

  final double scale;
  final Color ink;
  final Color halo;

  /// Grid lines: a design-tool pink that shows on light and dark frames.
  final Color gridInk;
  final double? gridPixels;
  final double gridOpacity;
  final (int, int)? lineStart;
  final (int, int)? lineEnd;
  final List<GradientStop> stops;
  final List<PixelRect> boxes;
  final List<String> boxLabels;

  Offset _at((int, int) point) => Offset(point.$1 * scale, point.$2 * scale);

  @override
  void paint(Canvas canvas, Size size) {
    _grid(canvas, size);
    _boxes(canvas, size);
    _line(canvas);
  }

  void _grid(Canvas canvas, Size size) {
    final step = (gridPixels ?? 0) * scale;
    if (step < 2) return;
    final paint = Paint()
      ..color = gridInk.withValues(alpha: gridOpacity)
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _boxes(Canvas canvas, Size size) {
    for (final (index, box) in boxes.indexed) {
      final rect = Rect.fromLTRB(
        box.left * scale,
        box.top * scale,
        box.right * scale,
        box.bottom * scale,
      );
      _stroke(canvas, (paint) => canvas.drawRect(rect, paint));
      if (index < boxLabels.length) {
        _label(
          canvas,
          size,
          boxLabels[index],
          rect.topLeft + const Offset(0, -22),
        );
      }
    }
    if (boxes.length == 2) _gapLines(canvas, boxes[0], boxes[1]);
  }

  /// Dashed-free guides between the facing edges of the two elements.
  void _gapLines(Canvas canvas, PixelRect a, PixelRect b) {
    final (first, second) = a.left <= b.left ? (a, b) : (b, a);
    if (second.left > first.right) {
      final y =
          (math.max(first.top, second.top) +
              math.min(first.bottom, second.bottom)) /
          2;
      _segment(
        canvas,
        Offset(first.right * scale, y * scale),
        Offset(second.left * scale, y * scale),
      );
    }
    final (upper, lower) = a.top <= b.top ? (a, b) : (b, a);
    if (lower.top > upper.bottom) {
      final x =
          (math.max(upper.left, lower.left) +
              math.min(upper.right, lower.right)) /
          2;
      _segment(
        canvas,
        Offset(x * scale, upper.bottom * scale),
        Offset(x * scale, lower.top * scale),
      );
    }
  }

  void _line(Canvas canvas) {
    final start = lineStart;
    final end = lineEnd;
    if (start == null || end == null || start == end) return;
    final a = _at(start);
    final b = _at(end);
    _segment(canvas, a, b);
    for (final stop in stops) {
      final point = Offset.lerp(a, b, stop.position)!;
      canvas
        ..drawCircle(point, 11, Paint()..color = halo)
        ..drawCircle(point, 8, Paint()..color = Color(stop.color.value));
    }
  }

  void _segment(Canvas canvas, Offset a, Offset b) {
    _stroke(canvas, (paint) => canvas.drawLine(a, b, paint));
    for (final end in [a, b]) {
      canvas
        ..drawCircle(end, 6, Paint()..color = halo)
        ..drawCircle(end, 4, Paint()..color = ink);
    }
  }

  /// A dark halo under a light line, so it shows on any frame.
  void _stroke(Canvas canvas, void Function(Paint) draw) {
    draw(
      Paint()
        ..color = halo
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    draw(
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  /// Kept inside the view: above the box, or inside its top when there
  /// is no room above.
  void _label(Canvas canvas, Size size, String text, Offset at) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: halo,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width + 10;
    final box = Rect.fromLTWH(
      at.dx.clamp(0, math.max(0, size.width - width)),
      at.dy < 0 ? at.dy + 26 : at.dy,
      width,
      painter.height + 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(6)),
      Paint()..color = ink,
    );
    painter.paint(canvas, box.topLeft + const Offset(5, 2));
  }

  @override
  bool shouldRepaint(ToolsPainter old) =>
      old.scale != scale ||
      old.gridPixels != gridPixels ||
      old.gridOpacity != gridOpacity ||
      old.lineStart != lineStart ||
      old.lineEnd != lineEnd ||
      old.stops != stops ||
      old.boxes != boxes ||
      old.ink != ink;
}
