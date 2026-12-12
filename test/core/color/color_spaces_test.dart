import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';

void main() {
  test('HSL round-trips every 7th color of the cube exactly', () {
    for (var r = 0; r < 256; r += 7) {
      for (var g = 0; g < 256; g += 7) {
        for (var b = 0; b < 256; b += 7) {
          final color = ArgbColor.fromRgb(red: r, green: g, blue: b);
          final back = ColorSpaces.fromHsl(ColorSpaces.toHsl(color));
          expect(back, color, reason: '$color');
        }
      }
    }
  });

  test('Lab matches reference values (D65)', () {
    final red = ColorSpaces.toLab(const ArgbColor(0xFFFF0000));
    expect(red.l, closeTo(53.24, 0.01));
    expect(red.a, closeTo(80.09, 0.01));
    expect(red.b, closeTo(67.20, 0.01));

    final white = ColorSpaces.toLab(const ArgbColor(0xFFFFFFFF));
    expect(white.l, closeTo(100, 0.01));
    expect(white.a, closeTo(0, 0.01));
    expect(white.b, closeTo(0, 0.01));
  });

  test('ΔE76: identical is 0, black/white is 100', () {
    const white = ArgbColor(0xFFFFFFFF);
    expect(ColorDistance.between(white, white), 0);
    expect(
      ColorDistance.between(white, const ArgbColor(0xFF000000)),
      closeTo(100, 0.01),
    );
  });
}
