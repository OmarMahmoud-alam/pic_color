import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// A horizontal dashed rule — the separator above the "الإجمالي النهائي" row
/// in Figma's payment summary. Lives in core because it is a plain design
/// primitive, not an orders concept.
class AppDashedDivider extends StatelessWidget {
  final Color? color;
  final double dashWidth;
  final double gapWidth;
  final double thickness;

  const AppDashedDivider({
    super.key,
    this.color,
    this.dashWidth = 4,
    this.gapWidth = 4,
    this.thickness = 1,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: thickness,
      width: double.infinity,
      child: CustomPaint(
        painter: _DashedLinePainter(
          color: color ?? context.colors.divider,
          dashWidth: dashWidth,
          gapWidth: gapWidth,
          thickness: thickness,
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  final double dashWidth;
  final double gapWidth;
  final double thickness;

  const _DashedLinePainter({
    required this.color,
    required this.dashWidth,
    required this.gapWidth,
    required this.thickness,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness;

    // Direction-agnostic: a dashed rule reads the same either way, so there
    // is nothing to mirror under RTL.
    for (double x = 0; x < size.width; x += dashWidth + gapWidth) {
      final end = (x + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, 0), Offset(end, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dashWidth != dashWidth ||
      oldDelegate.gapWidth != gapWidth ||
      oldDelegate.thickness != thickness;
}
