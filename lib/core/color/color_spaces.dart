import 'dart:math' as math;

import 'argb_color.dart';

class Hsl {
  const Hsl({
    required this.hue,
    required this.saturation,
    required this.lightness,
  });

  /// Degrees, 0 ≤ hue < 360.
  final double hue;

  /// 0–1.
  final double saturation;

  /// 0–1.
  final double lightness;
}

/// CIE L*a*b* under the D65 white point.
class Lab {
  const Lab(this.l, this.a, this.b);

  final double l;
  final double a;
  final double b;
}

abstract final class ColorSpaces {
  static Hsl toHsl(ArgbColor color) {
    final r = color.red / 255;
    final g = color.green / 255;
    final b = color.blue / 255;
    final maxC = math.max(r, math.max(g, b));
    final minC = math.min(r, math.min(g, b));
    final delta = maxC - minC;
    final lightness = (maxC + minC) / 2;
    if (delta == 0) {
      return Hsl(hue: 0, saturation: 0, lightness: lightness);
    }
    final saturation = delta / (1 - (2 * lightness - 1).abs());
    final double sector;
    if (maxC == r) {
      sector = ((g - b) / delta) % 6;
    } else if (maxC == g) {
      sector = (b - r) / delta + 2;
    } else {
      sector = (r - g) / delta + 4;
    }
    return Hsl(
      hue: (sector * 60) % 360,
      saturation: saturation.clamp(0, 1),
      lightness: lightness,
    );
  }

  static ArgbColor fromHsl(Hsl hsl, {int alpha = 0xFF}) {
    final chroma = (1 - (2 * hsl.lightness - 1).abs()) * hsl.saturation;
    final sector = (hsl.hue % 360) / 60;
    final x = chroma * (1 - (sector % 2 - 1).abs());
    final m = hsl.lightness - chroma / 2;
    final (r, g, b) = switch (sector.floor()) {
      0 => (chroma, x, 0.0),
      1 => (x, chroma, 0.0),
      2 => (0.0, chroma, x),
      3 => (0.0, x, chroma),
      4 => (x, 0.0, chroma),
      _ => (chroma, 0.0, x),
    };
    return ArgbColor.fromRgb(
      red: ((r + m) * 255).round(),
      green: ((g + m) * 255).round(),
      blue: ((b + m) * 255).round(),
      alpha: alpha,
    );
  }

  /// sRGB channel (0–255) to linear light (0–1).
  static double linearize(int channel) {
    final c = channel / 255;
    return c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4) * 1.0;
  }

  static Lab toLab(ArgbColor color) {
    final r = linearize(color.red);
    final g = linearize(color.green);
    final b = linearize(color.blue);
    final x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / _whiteX;
    final y = 0.2126729 * r + 0.7151522 * g + 0.0721750 * b;
    final z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / _whiteZ;
    final fx = _labF(x);
    final fy = _labF(y);
    final fz = _labF(z);
    return Lab(116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
  }

  static const double _whiteX = 0.95047;
  static const double _whiteZ = 1.08883;
  static const double _epsilon = 216 / 24389;
  static const double _kappa = 24389 / 27;

  static double _labF(double t) =>
      t > _epsilon ? math.pow(t, 1 / 3).toDouble() : (_kappa * t + 16) / 116;
}
