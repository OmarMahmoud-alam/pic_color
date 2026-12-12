import 'dart:typed_data';

import 'package:pic_color/core/color/color.dart';

/// Vertical bands, left to right; each band is `width × share` columns.
ScreenFrame bandsFrame(
  List<(int argb, int columns)> bands, {
  int height = 10,
  int densityDpi = 480,
}) {
  final width = bands.fold<int>(0, (sum, band) => sum + band.$2);
  final rgba = Uint8List(width * height * 4);
  var x0 = 0;
  for (final (argb, columns) in bands) {
    final color = ArgbColor(argb);
    for (var y = 0; y < height; y++) {
      for (var x = x0; x < x0 + columns; x++) {
        final offset = (y * width + x) * 4;
        rgba
          ..[offset] = color.red
          ..[offset + 1] = color.green
          ..[offset + 2] = color.blue
          ..[offset + 3] = 0xFF;
      }
    }
    x0 += columns;
  }
  return ScreenFrame(
    width: width,
    height: height,
    densityDpi: densityDpi,
    rgba: rgba,
  );
}
