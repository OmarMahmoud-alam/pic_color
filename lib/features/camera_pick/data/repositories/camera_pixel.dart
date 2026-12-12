import 'package:camera/camera.dart';

import 'package:pic_color/core/color/color.dart';

/// The average color of a small square at the center of a YUV 4:2:0
/// preview frame (Android's camera stream), converted with the JFIF
/// (full-range BT.601) equations. A live hint only: the frozen photo is
/// what gets measured.
abstract final class CameraPixel {
  static const int _radius = 4;

  static ArgbColor? center(CameraImage image) {
    if (image.planes.length < 3) return null;
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];
    final uvStep = uPlane.bytesPerPixel ?? 1;
    final cx = image.width ~/ 2;
    final cy = image.height ~/ 2;
    var r = 0.0, g = 0.0, b = 0.0;
    var n = 0;
    for (var y = cy - _radius; y <= cy + _radius; y += 2) {
      for (var x = cx - _radius; x <= cx + _radius; x += 2) {
        final yIndex = y * yPlane.bytesPerRow + x;
        final uvIndex = (y ~/ 2) * uPlane.bytesPerRow + (x ~/ 2) * uvStep;
        if (yIndex >= yPlane.bytes.length ||
            uvIndex >= uPlane.bytes.length ||
            uvIndex >= vPlane.bytes.length) {
          continue;
        }
        final luma = yPlane.bytes[yIndex].toDouble();
        final u = uPlane.bytes[uvIndex] - 128.0;
        final v = vPlane.bytes[uvIndex] - 128.0;
        r += luma + 1.402 * v;
        g += luma - 0.344136 * u - 0.714136 * v;
        b += luma + 1.772 * u;
        n++;
      }
    }
    if (n == 0) return null;
    return ArgbColor.fromRgb(
      red: (r / n).round(),
      green: (g / n).round(),
      blue: (b / n).round(),
    );
  }
}
