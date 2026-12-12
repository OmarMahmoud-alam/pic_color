import 'dart:math' as math;
import 'dart:typed_data';

import 'argb_color.dart';
import 'color_distance.dart';
import 'color_spaces.dart';
import 'screen_frame.dart';

/// Where one color sits on the screen (F10).
class ScreenPin {
  const ScreenPin({
    required this.color,
    required this.x,
    required this.y,
    required this.share,
  });

  final ArgbColor color;

  /// The pin's place as a fraction of the frame, 0–1 on each axis.
  final double x;
  final double y;

  /// The pinned region's share of the frame, 0–1.
  final double share;

  @override
  bool operator ==(Object other) =>
      other is ScreenPin &&
      other.color == color &&
      other.x == x &&
      other.y == y &&
      other.share == share;

  @override
  int get hashCode => Object.hash(color, x, y, share);
}

class PinRequest {
  const PinRequest({
    required this.frame,
    required this.colors,
    this.gridSide = 160,
    this.matchDistance = 12,
  });

  final ScreenFrame frame;

  /// The palette; one pin each, in this order, when the color is found.
  final List<ArgbColor> colors;

  /// The frame is shrunk to this longer side first.
  final int gridSide;

  /// A pixel belongs to its nearest palette color within this ΔE.
  final double matchDistance;
}

/// One pin per color, at the deepest point of that color's largest connected
/// region: never in a gap between two regions, never on an edge.
/// Deterministic; safe in `Isolate.run`.
abstract final class PinLocator {
  static List<ScreenPin> locate(PinRequest request) {
    final grid = request.frame.downscaled(request.gridSide);
    final width = grid.width;
    final height = grid.height;
    final owners = _owners(grid, request.colors, request.matchDistance);
    final labels = Int32List(width * height)..fillRange(0, width * height, -1);
    // Per color: the largest region's label and size.
    final bestLabel = List<int>.filled(request.colors.length, -1);
    final bestSize = List<int>.filled(request.colors.length, 0);
    var next = 0;
    final stack = <int>[];
    for (var start = 0; start < owners.length; start++) {
      final owner = owners[start];
      if (owner < 0 || labels[start] != -1) continue;
      final label = next++;
      var size = 0;
      labels[start] = label;
      stack.add(start);
      while (stack.isNotEmpty) {
        final cell = stack.removeLast();
        size++;
        final x = cell % width;
        final y = cell ~/ width;
        for (final neighbor in [
          if (x > 0) cell - 1,
          if (x < width - 1) cell + 1,
          if (y > 0) cell - width,
          if (y < height - 1) cell + width,
        ]) {
          if (labels[neighbor] == -1 && owners[neighbor] == owner) {
            labels[neighbor] = label;
            stack.add(neighbor);
          }
        }
      }
      if (size > bestSize[owner]) {
        bestSize[owner] = size;
        bestLabel[owner] = label;
      }
    }
    final total = width * height;
    return [
      for (var i = 0; i < request.colors.length; i++)
        if (bestLabel[i] != -1)
          _pinFor(
            request.colors[i],
            _deepest(labels, bestLabel[i], width, height),
            width,
            height,
            bestSize[i] / total,
          ),
    ];
  }

  static ScreenPin _pinFor(
    ArgbColor color,
    int cell,
    int width,
    int height,
    double share,
  ) => ScreenPin(
    color: color,
    x: (cell % width + 0.5) / width,
    y: (cell ~/ width + 0.5) / height,
    share: share,
  );

  /// Each cell's palette index, or -1 when no color is within the distance.
  static Int16List _owners(
    ScreenFrame grid,
    List<ArgbColor> colors,
    double matchDistance,
  ) {
    final labs = [for (final color in colors) ColorSpaces.toLab(color)];
    final cache = <int, int>{};
    final owners = Int16List(grid.width * grid.height);
    final bytes = grid.rgba;
    for (var cell = 0; cell < owners.length; cell++) {
      final offset = cell * 4;
      final rgb =
          (bytes[offset] << 16) | (bytes[offset + 1] << 8) | bytes[offset + 2];
      owners[cell] = cache.putIfAbsent(rgb, () {
        final lab = ColorSpaces.toLab(ArgbColor(0xFF000000 | rgb));
        var best = -1;
        var bestDistance = matchDistance;
        for (var i = 0; i < labs.length; i++) {
          final distance = ColorDistance.cie76(lab, labs[i]);
          if (distance < bestDistance) {
            bestDistance = distance;
            best = i;
          }
        }
        return best;
      });
    }
    return owners;
  }

  /// The region's cell farthest from its border (a chamfer distance
  /// transform); ties go to the one nearest the region's centroid.
  static int _deepest(Int32List labels, int label, int width, int height) {
    var minX = width, minY = height, maxX = -1, maxY = -1;
    var sumX = 0.0, sumY = 0.0, count = 0;
    for (var cell = 0; cell < labels.length; cell++) {
      if (labels[cell] != label) continue;
      final x = cell % width;
      final y = cell ~/ width;
      minX = math.min(minX, x);
      maxX = math.max(maxX, x);
      minY = math.min(minY, y);
      maxY = math.max(maxY, y);
      sumX += x;
      sumY += y;
      count++;
    }
    final boxWidth = maxX - minX + 1;
    final boxHeight = maxY - minY + 1;
    final depth = Int32List(boxWidth * boxHeight);
    int at(int x, int y) => x < 0 || y < 0 || x >= boxWidth || y >= boxHeight
        ? 0
        : depth[y * boxWidth + x];
    for (var y = 0; y < boxHeight; y++) {
      for (var x = 0; x < boxWidth; x++) {
        final inside = labels[(y + minY) * width + (x + minX)] == label;
        depth[y * boxWidth + x] = inside
            ? 1 + math.min(at(x - 1, y), at(x, y - 1))
            : 0;
      }
    }
    for (var y = boxHeight - 1; y >= 0; y--) {
      for (var x = boxWidth - 1; x >= 0; x--) {
        final index = y * boxWidth + x;
        if (depth[index] == 0) continue;
        depth[index] = math.min(
          depth[index],
          1 + math.min(at(x + 1, y), at(x, y + 1)),
        );
      }
    }
    final centerX = sumX / count - minX;
    final centerY = sumY / count - minY;
    var best = -1;
    var bestDepth = 0;
    var bestDistance = double.infinity;
    for (var index = 0; index < depth.length; index++) {
      final value = depth[index];
      if (value == 0 || value < bestDepth) continue;
      final dx = index % boxWidth - centerX;
      final dy = index ~/ boxWidth - centerY;
      final distance = dx * dx + dy * dy;
      if (value > bestDepth || distance < bestDistance) {
        best = index;
        bestDepth = value;
        bestDistance = distance;
      }
    }
    return (best ~/ boxWidth + minY) * width + (best % boxWidth + minX);
  }
}
