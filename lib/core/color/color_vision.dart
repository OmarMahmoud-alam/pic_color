import 'dart:math' as math;

import 'argb_color.dart';
import 'color_spaces.dart';

/// Color vision deficiencies to simulate (F25). The three dichromacies use
/// Machado, Oliveira & Fernandes 2009 at severity 1.0; achromatopsia is
/// plain relative luminance (Machado does not model it).
enum ColorVision {
  normal([1, 0, 0, 0, 1, 0, 0, 0, 1]),
  protanopia([
    0.152286, 1.052583, -0.204868, //
    0.114503, 0.786281, 0.099216,
    -0.003882, -0.048116, 1.051998,
  ]),
  deuteranopia([
    0.367322, 0.860646, -0.227968, //
    0.280085, 0.672501, 0.047413,
    -0.011820, 0.042940, 0.968881,
  ]),
  tritanopia([
    1.255528, -0.076749, -0.178779, //
    -0.078411, 0.930809, 0.147602,
    0.004733, 0.691367, 0.303900,
  ]),
  achromatopsia([
    0.2126, 0.7152, 0.0722, //
    0.2126, 0.7152, 0.0722,
    0.2126, 0.7152, 0.0722,
  ]);

  const ColorVision(this.matrix);

  /// Row-major 3×3, applied to linear RGB.
  final List<double> matrix;

  /// The color as this vision sees it, done properly: decode sRGB, apply
  /// the matrix in linear light, encode again.
  ArgbColor simulate(ArgbColor color) {
    final r = ColorSpaces.linearize(color.red);
    final g = ColorSpaces.linearize(color.green);
    final b = ColorSpaces.linearize(color.blue);
    final m = matrix;
    return ArgbColor.fromRgb(
      red: _encode(m[0] * r + m[1] * g + m[2] * b),
      green: _encode(m[3] * r + m[4] * g + m[5] * b),
      blue: _encode(m[6] * r + m[7] * g + m[8] * b),
      alpha: color.alpha,
    );
  }

  /// A 5×4 matrix for Flutter's `ColorFilter.matrix`. That filter works on
  /// sRGB values, so this is the same matrix without the gamma step: close
  /// enough to preview, while [simulate] gives the exact colors.
  List<double> get filterMatrix {
    final m = matrix;
    return [
      m[0], m[1], m[2], 0, 0, //
      m[3], m[4], m[5], 0, 0,
      m[6], m[7], m[8], 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static int _encode(double linear) {
    final v = linear.clamp(0.0, 1.0);
    final s = v <= 0.0031308 ? 12.92 * v : 1.055 * math.pow(v, 1 / 2.4) - 0.055;
    return (s * 255).round();
  }
}
