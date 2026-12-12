import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';

void main() {
  const twitter = ArgbColor(0xFF1DA1F2);

  group('ColorFormatter.format', () {
    final cases = {
      ColorFormat.hex: '#1DA1F2',
      ColorFormat.rgb: 'rgb(29, 161, 242)',
      ColorFormat.hsl: 'hsl(203, 89%, 53%)',
      ColorFormat.flutter: 'Color(0xFF1DA1F2)',
      ColorFormat.android: '#FF1DA1F2',
    };
    for (final entry in cases.entries) {
      test(entry.key.name, () {
        expect(ColorFormatter.format(twitter, entry.key), entry.value);
      });
    }

    test('hex keeps alpha only when not opaque', () {
      expect(ColorFormatter.hex(const ArgbColor(0x801DA1F2)), '#1DA1F280');
    });

    test('pads small values', () {
      expect(ColorFormatter.hex(const ArgbColor(0xFF00000A)), '#00000A');
    });
  });

  group('ColorFormatter.parseHex', () {
    test('accepts 6 and 3 digits, any case, with or without #', () {
      expect(ColorFormatter.parseHex('#1da1f2'), twitter);
      expect(ColorFormatter.parseHex('1DA1F2'), twitter);
      expect(ColorFormatter.parseHex(' #fa0 '), const ArgbColor(0xFFFFAA00));
    });

    test('rejects anything else', () {
      for (final input in ['', '#', '12345', '#GGGGGG', '1DA1F2FF', 'rgb']) {
        expect(ColorFormatter.parseHex(input), isNull, reason: input);
      }
    });
  });

  test('ArgbColor channels and clamping', () {
    expect(twitter.red, 29);
    expect(twitter.green, 161);
    expect(twitter.blue, 242);
    expect(twitter.alpha, 255);
    expect(
      ArgbColor.fromRgb(red: 300, green: -4, blue: 16),
      const ArgbColor(0xFFFF0010),
    );
  });
}
