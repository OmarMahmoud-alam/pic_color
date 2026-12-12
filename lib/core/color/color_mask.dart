import 'dart:typed_data';

import 'argb_color.dart';
import 'color_distance.dart';
import 'color_spaces.dart';
import 'screen_frame.dart';

class MaskFieldRequest {
  const MaskFieldRequest({required this.frame, required this.target});

  /// Already shrunk: one value per pixel of this frame.
  final ScreenFrame frame;
  final ArgbColor target;
}

/// "Light up one color" (F11). The ΔE of every pixel from the target is
/// computed once (in an isolate); each threshold then only compares.
abstract final class ColorMask {
  /// 70% black over everything else.
  static const int dimAlpha = 179;

  static Float32List distances(MaskFieldRequest request) {
    final target = ColorSpaces.toLab(request.target);
    final bytes = request.frame.rgba;
    final field = Float32List(request.frame.width * request.frame.height);
    final cache = <int, double>{};
    for (var cell = 0; cell < field.length; cell++) {
      final offset = cell * 4;
      final rgb =
          (bytes[offset] << 16) | (bytes[offset + 1] << 8) | bytes[offset + 2];
      field[cell] = cache.putIfAbsent(
        rgb,
        () => ColorDistance.cie76(
          ColorSpaces.toLab(ArgbColor(0xFF000000 | rgb)),
          target,
        ),
      );
    }
    return field;
  }

  /// RGBA: clear where the pixel is within [threshold], dim black elsewhere.
  static Uint8List overlay(Float32List distances, double threshold) {
    final rgba = Uint8List(distances.length * 4);
    for (var cell = 0; cell < distances.length; cell++) {
      if (distances[cell] > threshold) rgba[cell * 4 + 3] = dimAlpha;
    }
    return rgba;
  }

  /// The fraction of pixels left lit, 0–1.
  static double litShare(Float32List distances, double threshold) {
    if (distances.isEmpty) return 0;
    var lit = 0;
    for (final distance in distances) {
      if (distance <= threshold) lit++;
    }
    return lit / distances.length;
  }
}
