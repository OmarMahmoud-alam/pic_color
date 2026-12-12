import 'dart:math' as math;

import 'argb_color.dart';
import 'color_spaces.dart';

/// Perceptual distance (ΔE). Below ~2.3 two colors look the same.
abstract final class ColorDistance {
  static double cie76(Lab first, Lab second) {
    final dl = first.l - second.l;
    final da = first.a - second.a;
    final db = first.b - second.b;
    return math.sqrt(dl * dl + da * da + db * db);
  }

  static double between(ArgbColor first, ArgbColor second) =>
      cie76(ColorSpaces.toLab(first), ColorSpaces.toLab(second));

  /// CIEDE2000 (Sharma, Wu & Dalal 2005), kL = kC = kH = 1 (F19).
  static double ciede2000(Lab first, Lab second) {
    const rad = math.pi / 180;
    final c1 = math.sqrt(first.a * first.a + first.b * first.b);
    final c2 = math.sqrt(second.a * second.a + second.b * second.b);
    final cMean = (c1 + c2) / 2;
    final c7 = math.pow(cMean, 7);
    final g = 0.5 * (1 - math.sqrt(c7 / (c7 + math.pow(25, 7))));
    final a1 = first.a * (1 + g);
    final a2 = second.a * (1 + g);
    final cp1 = math.sqrt(a1 * a1 + first.b * first.b);
    final cp2 = math.sqrt(a2 * a2 + second.b * second.b);
    final hp1 = _hueDegrees(first.b, a1);
    final hp2 = _hueDegrees(second.b, a2);

    final dl = second.l - first.l;
    final dc = cp2 - cp1;
    var dh = 0.0;
    if (cp1 * cp2 != 0) {
      dh = hp2 - hp1;
      if (dh > 180) {
        dh -= 360;
      } else if (dh < -180) {
        dh += 360;
      }
    }
    final dH = 2 * math.sqrt(cp1 * cp2) * math.sin(dh * rad / 2);

    final lMean = (first.l + second.l) / 2;
    final cpMean = (cp1 + cp2) / 2;
    var hMean = hp1 + hp2;
    if (cp1 * cp2 != 0) {
      if ((hp1 - hp2).abs() <= 180) {
        hMean /= 2;
      } else {
        hMean = hMean < 360 ? (hMean + 360) / 2 : (hMean - 360) / 2;
      }
    }
    final t =
        1 -
        0.17 * math.cos((hMean - 30) * rad) +
        0.24 * math.cos(2 * hMean * rad) +
        0.32 * math.cos((3 * hMean + 6) * rad) -
        0.20 * math.cos((4 * hMean - 63) * rad);
    final dTheta = 30 * math.exp(-math.pow((hMean - 275) / 25, 2));
    final cp7 = math.pow(cpMean, 7);
    final rc = 2 * math.sqrt(cp7 / (cp7 + math.pow(25, 7)));
    final l50 = (lMean - 50) * (lMean - 50);
    final sl = 1 + 0.015 * l50 / math.sqrt(20 + l50);
    final sc = 1 + 0.045 * cpMean;
    final sh = 1 + 0.015 * cpMean * t;
    final rt = -math.sin(2 * dTheta * rad) * rc;
    final tl = dl / sl;
    final tc = dc / sc;
    final th = dH / sh;
    return math.sqrt(tl * tl + tc * tc + th * th + rt * tc * th);
  }

  static double ciede2000Between(ArgbColor first, ArgbColor second) =>
      ciede2000(ColorSpaces.toLab(first), ColorSpaces.toLab(second));

  static double _hueDegrees(double b, double a) {
    if (a == 0 && b == 0) return 0;
    final h = math.atan2(b, a) * 180 / math.pi;
    return h < 0 ? h + 360 : h;
  }
}

/// How alike two colors look (F19).
enum ColorMatch {
  /// ΔE00 < 2.3: the eye can't tell them apart.
  same,

  /// ΔE00 < 5.
  close,
  different;

  static ColorMatch of(double deltaE) => deltaE < 2.3
      ? same
      : deltaE < 5
      ? close
      : different;
}
