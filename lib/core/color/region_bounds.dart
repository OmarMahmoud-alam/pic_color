import 'dart:typed_data';

import 'screen_frame.dart';

/// A rectangle in frame pixels; [right] and [bottom] are exclusive.
class PixelRect {
  const PixelRect(this.left, this.top, this.right, this.bottom);

  final int left;
  final int top;
  final int right;
  final int bottom;

  int get width => right - left;
  int get height => bottom - top;

  /// Empty space between two boxes along x and y (0 where they overlap).
  static (int, int) gap(PixelRect a, PixelRect b) {
    final horizontal = b.left >= a.right
        ? b.left - a.right
        : a.left >= b.right
        ? a.left - b.right
        : 0;
    final vertical = b.top >= a.bottom
        ? b.top - a.bottom
        : a.top >= b.bottom
        ? a.top - b.bottom
        : 0;
    return (horizontal, vertical);
  }

  @override
  bool operator ==(Object other) =>
      other is PixelRect &&
      other.left == left &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);

  @override
  String toString() => 'PixelRect($left, $top, $right, $bottom)';
}

class RegionRequest {
  const RegionRequest({
    required this.frame,
    required this.x,
    required this.y,
    this.tolerance = 3,
  });

  final ScreenFrame frame;
  final int x;
  final int y;

  /// Largest per-channel difference that still counts as the same fill.
  /// Captures are lossless, and a card is often only a few levels off
  /// the page behind it, so this stays small.
  final int tolerance;
}

/// The box around the touched element (F22, without Accessibility): flood
/// fills the pixels whose color matches the touched one and returns their
/// bounds. Works for buttons, cards and chips with a flat fill.
abstract final class RegionBounds {
  static PixelRect find(RegionRequest request) {
    final frame = request.frame;
    final width = frame.width;
    final height = frame.height;
    final rgba = frame.rgba;
    final seed = (request.y * width + request.x) * 4;
    final r0 = rgba[seed], g0 = rgba[seed + 1], b0 = rgba[seed + 2];
    final tolerance = request.tolerance;

    bool same(int index) {
      final o = index * 4;
      return (rgba[o] - r0).abs() <= tolerance &&
          (rgba[o + 1] - g0).abs() <= tolerance &&
          (rgba[o + 2] - b0).abs() <= tolerance;
    }

    final seen = Uint8List(width * height);
    final stack = <int>[request.y * width + request.x];
    seen[stack.first] = 1;
    var left = request.x,
        right = request.x,
        top = request.y,
        bottom = request.y;
    while (stack.isNotEmpty) {
      final index = stack.removeLast();
      final x = index % width;
      final y = index ~/ width;
      if (x < left) left = x;
      if (x > right) right = x;
      if (y < top) top = y;
      if (y > bottom) bottom = y;
      void visit(int next) {
        if (seen[next] == 0 && same(next)) {
          seen[next] = 1;
          stack.add(next);
        }
      }

      if (x > 0) visit(index - 1);
      if (x < width - 1) visit(index + 1);
      if (y > 0) visit(index - width);
      if (y < height - 1) visit(index + width);
    }
    return PixelRect(left, top, right + 1, bottom + 1);
  }
}
