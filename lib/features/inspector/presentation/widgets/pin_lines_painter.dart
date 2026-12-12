import 'package:flutter/material.dart';

import 'package:pic_color/features/inspector/domain/entities/pin_layout.dart';

/// A line from each moved pin back to the spot it is about, with a dot there.
class PinLinesPainter extends CustomPainter {
  const PinLinesPainter({required this.pins, required this.color});

  final List<PlacedPin> pins;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final dot = Paint()..color = color;
    for (final pin in pins.where((pin) => pin.moved)) {
      final anchor = Offset(pin.anchorX, pin.anchorY);
      canvas
        ..drawLine(anchor, Offset(pin.x, pin.y), line)
        ..drawCircle(anchor, 3, dot);
    }
  }

  @override
  bool shouldRepaint(PinLinesPainter oldDelegate) =>
      oldDelegate.pins != pins || oldDelegate.color != color;
}
