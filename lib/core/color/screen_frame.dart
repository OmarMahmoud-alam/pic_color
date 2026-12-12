import 'dart:typed_data';

import 'argb_color.dart';

/// One captured screen as tightly packed RGBA bytes (no row padding).
class ScreenFrame {
  ScreenFrame({
    required this.width,
    required this.height,
    required this.densityDpi,
    required this.rgba,
  }) : assert(rgba.length == width * height * 4, 'rgba size mismatch');

  final int width;
  final int height;
  final int densityDpi;
  final Uint8List rgba;

  static const int _baselineDpi = 160;

  /// Above this share of pure-black pixels the frame counts as blank
  /// (a `FLAG_SECURE` window or a single-app projection).
  static const double blankThreshold = 0.99;

  int get pixelCount => width * height;

  bool contains(int x, int y) => x >= 0 && y >= 0 && x < width && y < height;

  ArgbColor pixelAt(int x, int y) {
    if (!contains(x, y)) {
      throw RangeError('($x, $y) is outside $width×$height');
    }
    final offset = (y * width + x) * 4;
    return ArgbColor.fromRgb(
      red: rgba[offset],
      green: rgba[offset + 1],
      blue: rgba[offset + 2],
      alpha: rgba[offset + 3],
    );
  }

  double toDp(num px) => px * _baselineDpi / densityDpi;

  /// The square of up to [side]×[side] pixels around ([x], [y]), moved
  /// inward at the edges: the saved-color thumbnail (≤256px, F04).
  ScreenFrame cropAround(int x, int y, int side) {
    final width = side.clamp(1, this.width);
    final height = side.clamp(1, this.height);
    final left = (x - width ~/ 2).clamp(0, this.width - width);
    final top = (y - height ~/ 2).clamp(0, this.height - height);
    final out = Uint8List(width * height * 4);
    for (var row = 0; row < height; row++) {
      final source = ((top + row) * this.width + left) * 4;
      out.setRange(row * width * 4, (row + 1) * width * 4, rgba, source);
    }
    return ScreenFrame(
      width: width,
      height: height,
      densityDpi: densityDpi,
      rgba: out,
    );
  }

  /// The [size]×[size] square centred on ([x], [y]), row by row, for the
  /// loupe. Cells outside the frame are null. [size] must be odd.
  List<ArgbColor?> neighborhood(int x, int y, int size) {
    assert(size.isOdd, 'size must be odd so one cell is the centre');
    final half = size ~/ 2;
    return [
      for (var row = y - half; row <= y + half; row++)
        for (var column = x - half; column <= x + half; column++)
          contains(column, row) ? pixelAt(column, row) : null,
    ];
  }

  bool get isBlank {
    var black = 0;
    for (var offset = 0; offset < rgba.length; offset += 4) {
      if (rgba[offset] == 0 && rgba[offset + 1] == 0 && rgba[offset + 2] == 0) {
        black++;
      }
    }
    return black >= pixelCount * blankThreshold;
  }

  /// Nearest-neighbour copy whose longer side is at most [maxSide]. Nearest
  /// (not averaging) keeps only colors that are really on screen.
  ScreenFrame downscaled(int maxSide) {
    final longer = width > height ? width : height;
    if (longer <= maxSide) return this;
    final scale = maxSide / longer;
    final newWidth = (width * scale).round().clamp(1, maxSide);
    final newHeight = (height * scale).round().clamp(1, maxSide);
    final out = Uint8List(newWidth * newHeight * 4);
    for (var y = 0; y < newHeight; y++) {
      final sourceRow = (y * height ~/ newHeight) * width;
      for (var x = 0; x < newWidth; x++) {
        final source = (sourceRow + x * width ~/ newWidth) * 4;
        out.setRange(
          (y * newWidth + x) * 4,
          (y * newWidth + x) * 4 + 4,
          rgba,
          source,
        );
      }
    }
    return ScreenFrame(
      width: newWidth,
      height: newHeight,
      densityDpi: (densityDpi * scale).round(),
      rgba: out,
    );
  }
}
