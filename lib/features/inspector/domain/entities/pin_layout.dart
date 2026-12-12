import 'dart:math' as math;

/// Where a pin's marker goes, and where it points.
class PlacedPin {
  const PlacedPin({
    required this.anchorX,
    required this.anchorY,
    required this.x,
    required this.y,
  });

  /// The spot on the screen the pin is about.
  final double anchorX;
  final double anchorY;

  /// Where the marker is drawn; differs from the anchor when it was moved.
  final double x;
  final double y;

  bool get moved => x != anchorX || y != anchorY;
}

/// Keeps markers at least [minGap] apart (F10): each one, in order, stays on
/// its anchor if free, else tries rings of 8 directions around it. Markers
/// stay between [top] and [bottom] (the space the cards leave free); one
/// whose anchor is under a card is moved and points back to it.
abstract final class PinLayout {
  static const int _rings = 6;

  static List<PlacedPin> spread({
    required List<(double, double)> anchors,
    required double minGap,
    required double width,
    required double height,
    double? top,
    double? bottom,
    double margin = 24,
  }) {
    final low = (top ?? 0) + margin;
    final high = math.max(low, (bottom ?? height) - margin);
    final placed = <PlacedPin>[];
    for (final (anchorX, anchorY) in anchors) {
      var spot = (anchorX, anchorY.clamp(low, high));
      if (!_free(spot, placed, minGap)) {
        spot = _search(
          spot.$1,
          spot.$2,
          placed,
          minGap,
          width,
          low,
          high,
          margin,
        );
      }
      placed.add(
        PlacedPin(anchorX: anchorX, anchorY: anchorY, x: spot.$1, y: spot.$2),
      );
    }
    return placed;
  }

  static (double, double) _search(
    double anchorX,
    double anchorY,
    List<PlacedPin> placed,
    double minGap,
    double width,
    double low,
    double high,
    double margin,
  ) {
    for (var ring = 1; ring <= _rings; ring++) {
      for (var direction = 0; direction < 8; direction++) {
        final angle = direction * math.pi / 4 - math.pi / 2;
        final spot = (
          (anchorX + math.cos(angle) * minGap * ring).clamp(
            margin,
            width - margin,
          ),
          (anchorY + math.sin(angle) * minGap * ring).clamp(low, high),
        );
        if (_free(spot, placed, minGap)) return spot;
      }
    }
    return (anchorX, anchorY);
  }

  static bool _free(
    (double, double) spot,
    List<PlacedPin> placed,
    double minGap,
  ) {
    for (final pin in placed) {
      final dx = pin.x - spot.$1;
      final dy = pin.y - spot.$2;
      if (dx * dx + dy * dy < minGap * minGap) return false;
    }
    return true;
  }
}
