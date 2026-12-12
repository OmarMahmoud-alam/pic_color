import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';

ArgbColor _hex(String value) => ColorFormatter.parseHex(value)!;

void main() {
  // Reference ratios computed with the WCAG 2.x formula (same as WebAIM).
  const pairs = [
    ('000000', 'FFFFFF', 21.0),
    ('777777', 'FFFFFF', 4.4781),
    ('767676', 'FFFFFF', 4.5422),
    ('595959', 'FFFFFF', 7.0047),
    ('FF0000', 'FFFFFF', 3.9985),
    ('0000FF', 'FFFFFF', 8.5925),
    ('008000', 'FFFFFF', 5.1374),
    ('1DA1F2', 'FFFFFF', 2.8255),
    ('1DA1F2', '14171A', 6.3676),
    ('FFFF00', '000000', 19.556),
  ];

  for (final (foreground, background, ratio) in pairs) {
    test('#$foreground on #$background = $ratio', () {
      final result = Contrast.between(_hex(foreground), _hex(background));
      expect(result.ratio, closeTo(ratio, 0.001));
    });
  }

  test('order does not matter and same color is 1:1', () {
    final a = _hex('1DA1F2');
    final b = _hex('14171A');
    expect(Contrast.between(a, b).ratio, Contrast.between(b, a).ratio);
    expect(Contrast.between(a, a).ratio, 1);
  });

  test('levels sit exactly on the thresholds', () {
    final gray77 = Contrast.between(_hex('777777'), _hex('FFFFFF'));
    expect(gray77.passesAaNormal, isFalse);
    expect(gray77.passesAaLarge, isTrue);

    final gray76 = Contrast.between(_hex('767676'), _hex('FFFFFF'));
    expect(gray76.passesAaNormal, isTrue);
    expect(gray76.passesAaaNormal, isFalse);
    expect(gray76.passesAaaLarge, isTrue);
  });

  test('bestTextOn picks the more readable of black and white', () {
    expect(Contrast.bestTextOn(_hex('14171A')), _hex('FFFFFF'));
    expect(Contrast.bestTextOn(_hex('F5F8FA')), _hex('000000'));
    expect(Contrast.bestTextOn(_hex('1DA1F2')), _hex('000000'));
  });

  test('label is cut to two decimals, like WebAIM', () {
    expect(Contrast.between(_hex('777777'), _hex('FFFFFF')).label, '4.47:1');
    expect(Contrast.between(_hex('000000'), _hex('FFFFFF')).label, '21.00:1');
  });

  test('a failing text color gets the nearest passing lightness', () {
    final background = _hex('FFFFFF');
    final suggestion = Contrast.nearestPassing(_hex('1DA1F2'), background)!;
    expect(Contrast.between(suggestion, background).passesAaNormal, isTrue);
    final before = ColorSpaces.toHsl(_hex('1DA1F2'));
    final after = ColorSpaces.toHsl(suggestion);
    expect(after.hue, closeTo(before.hue, 1.5));
    expect(after.lightness, lessThan(before.lightness));
    // Nearest: one step less dark would fail.
    final lighter = ColorSpaces.fromHsl(
      Hsl(
        hue: after.hue,
        saturation: after.saturation,
        lightness: after.lightness + 0.01,
      ),
    );
    expect(Contrast.between(lighter, background).passesAaNormal, isFalse);
  });

  test('a passing color is its own suggestion; dark bg goes lighter', () {
    expect(
      Contrast.nearestPassing(_hex('595959'), _hex('FFFFFF')),
      _hex('595959'),
    );
    final up = Contrast.nearestPassing(_hex('444444'), _hex('14171A'))!;
    expect(Contrast.between(up, _hex('14171A')).passesAaNormal, isTrue);
    expect(ColorSpaces.toHsl(up).lightness, greaterThan(0.27));
  });
}
