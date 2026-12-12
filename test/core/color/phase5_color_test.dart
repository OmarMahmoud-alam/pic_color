import 'dart:typed_data';

import 'package:flutter/material.dart' show Brightness, Color, ColorScheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';

import 'pin_locator_test.dart' show paintedFrame;

void main() {
  group('CIEDE2000 (F19)', () {
    // Sharma, Wu & Dalal 2005, table 1.
    const pairs = [
      (Lab(50, 2.6772, -79.7751), Lab(50, 0, -82.7485), 2.0425),
      (Lab(50, 0, 0), Lab(50, -1, 2), 2.3669),
      (Lab(50, 2.5, 0), Lab(73, 25, -18), 27.1492),
      (
        Lab(60.2574, -34.0099, 36.2677),
        Lab(60.4626, -34.1751, 39.4387),
        1.2644,
      ),
      (Lab(2.0776, 0.0795, -1.135), Lab(0.9033, -0.0636, -0.5514), 0.9082),
      (Lab(50, 2.5, 0), Lab(50, 0, -2.5), 4.3065),
    ];
    for (final (a, b, expected) in pairs) {
      test('ΔE00 = $expected', () {
        expect(ColorDistance.ciede2000(a, b), closeTo(expected, 1e-4));
        expect(ColorDistance.ciede2000(b, a), closeTo(expected, 1e-4));
      });
    }

    test('verdicts at 2.3 and 5', () {
      expect(ColorMatch.of(2.29), ColorMatch.same);
      expect(ColorMatch.of(4.99), ColorMatch.close);
      expect(ColorMatch.of(5), ColorMatch.different);
    });
  });

  group('names and references (F18)', () {
    test('exact matches find themselves', () {
      expect(ColorNames.nearestCss(const ArgbColor(0xFFFF0000)).name, 'red');
      expect(
        ColorNames.nearestTailwind(const ArgbColor(0xFF0284C7)).name,
        'sky-600',
      );
      expect(
        ColorNames.nearestMaterial(const ArgbColor(0xFF2196F3)).name,
        'Colors.blue[500]',
      );
      expect(ColorNames.css, hasLength(139));
      expect(ReferencePalettes.tailwind, hasLength(242));
    });

    test('Arabic description by hue and tone', () {
      final navy = ColorNames.describe(const ArgbColor(0xFF0A2A80));
      expect(navy.hue, HueName.blue);
      expect(navy.tone, ToneName.dark);
      expect(
        ColorNames.describe(const ArgbColor(0xFF808080)).hue,
        HueName.gray,
      );
      expect(
        ColorNames.describe(const ArgbColor(0xFFFFCA29)).hue,
        HueName.yellow,
      );
    });
  });

  group('harmonies (F18)', () {
    test('9 shades light to dark with the color itself in place', () {
      const color = ArgbColor(0xFF1E88E5);
      final shades = ColorHarmony.shades(color);
      expect(shades, hasLength(9));
      expect(shades[ColorHarmony.nearestShade(color)], color);
      final lightness = [
        for (final s in shades) ColorSpaces.toHsl(s).lightness,
      ];
      for (var i = 1; i < lightness.length; i++) {
        expect(lightness[i], lessThan(lightness[i - 1]));
      }
    });

    test('complement of red is cyan; triadic and analogous', () {
      const red = ArgbColor(0xFFFF0000);
      expect(ColorHarmony.complementary(red), const ArgbColor(0xFF00FFFF));
      expect(ColorHarmony.triadic(red), const [
        ArgbColor(0xFF00FF00),
        ArgbColor(0xFF0000FF),
      ]);
      expect(ColorHarmony.analogous(red).first.red, 0xFF);
    });
  });

  group('export (F15, F16)', () {
    final palette = ExportPalette.withRoles(
      name: 'Twitter',
      source: 'com.twitter.android',
      entries: const [
        ExportEntry(color: ArgbColor(0xFFF5F8FA), share: 0.71),
        ExportEntry(color: ArgbColor(0xFF1DA1F2), share: 0.12),
        ExportEntry(color: ArgbColor(0xFF14171A), share: 0.08),
      ],
    );

    test('roles as in DATA.md §5', () {
      expect(palette.colorOf(ThemeRole.surface), const ArgbColor(0xFFF5F8FA));
      expect(palette.colorOf(ThemeRole.primary), const ArgbColor(0xFF1DA1F2));
      expect(palette.colorOf(ThemeRole.secondary), const ArgbColor(0xFF14171A));
      expect(palette.isLight, isTrue);
    });

    test('reassigning a role takes it from the old owner', () {
      final swapped = palette.assign(2, ThemeRole.primary);
      expect(swapped.colorOf(ThemeRole.primary), const ArgbColor(0xFF14171A));
      expect(swapped.entries[1].role, isNull);
      expect(PaletteExporter.named(swapped)[1].$1, 'extra1');
    });

    test('Flutter file', () {
      final dart = PaletteExporter.flutter(palette);
      expect(dart, contains('const picColorScheme = ColorScheme.light('));
      expect(dart, contains('  primary: Color(0xFF1DA1F2),'));
      expect(dart, contains('  onPrimary: Color(0xFF000000),'));
      expect(dart, contains('  surface: Color(0xFFF5F8FA),'));
      expect(dart, contains('  onSurface: Color(0xFF000000),'));
      expect(dart, isNot(contains('PicColors')));
      final extra = PaletteExporter.flutter(palette.assign(0, null));
      expect(extra, contains('class PicColors extends ThemeExtension'));
      expect(extra, contains('      extra1: Color(0xFFF5F8FA),'));
    });

    test('CSS, JSON, Tailwind and colors.xml', () {
      expect(
        PaletteExporter.css(palette),
        ':root {\n'
        '  --pc-surface: #F5F8FA;\n'
        '  --pc-primary: #1DA1F2;\n'
        '  --pc-secondary: #14171A;\n'
        '}\n',
      );
      final json = PaletteExporter.json(palette);
      expect(json, contains('"source": "com.twitter.android"'));
      expect(
        json,
        contains('{ "role": "primary", "hex": "#1DA1F2", "share": 0.12 }'),
      );
      expect(
        PaletteExporter.tailwind(palette),
        contains("          primary: '#1DA1F2',"),
      );
      expect(
        PaletteExporter.android(palette),
        contains('    <color name="primary">#FF1DA1F2</color>'),
      );
    });
  });

  group('seed scheme (F20)', () {
    for (final seed in const [0xFF1DA1F2, 0xFFFFCA29, 0xFF6750A4, 0xFF0F0F19]) {
      test('matches ColorScheme.fromSeed for ${seed.toRadixString(16)}', () {
        final ours = SeedScheme.from(ArgbColor(seed));
        for (final (brightness, roles) in [
          (Brightness.light, ours.light),
          (Brightness.dark, ours.dark),
        ]) {
          final flutter = ColorScheme.fromSeed(
            seedColor: Color(seed),
            brightness: brightness,
          );
          final expected = <String, Color>{
            'primary': flutter.primary,
            'onPrimary': flutter.onPrimary,
            'primaryContainer': flutter.primaryContainer,
            'secondary': flutter.secondary,
            'tertiary': flutter.tertiary,
            'error': flutter.error,
            'surface': flutter.surface,
            'onSurface': flutter.onSurface,
            'surfaceContainerHighest': flutter.surfaceContainerHighest,
            'outline': flutter.outline,
            'inversePrimary': flutter.inversePrimary,
          };
          expected.forEach((role, color) {
            expect(roles[role]!.value, color.toARGB32(), reason: role);
          });
        }
        expect(ours.palettes['primary'], hasLength(SeedScheme.tones.length));
        expect(ours.toFlutter(), contains('brightness: Brightness.dark,'));
      });
    }
  });

  group('gradient (F21)', () {
    int lerp(int a, int b, double t) {
      int ch(int shift) {
        final x = (a >> shift) & 0xFF;
        final y = (b >> shift) & 0xFF;
        return (x + (y - x) * t).round();
      }

      return 0xFF000000 | ch(16) << 16 | ch(8) << 8 | ch(0);
    }

    test('two colors: two stops at the ends', () {
      final frame = paintedFrame(
        200,
        20,
        (x, y) => lerp(0xFFE53935, 0xFF1E88E5, x / 199),
      );
      final result = GradientDetector.detect(
        GradientRequest(
          frame: frame,
          startX: 0,
          startY: 10,
          endX: 199,
          endY: 10,
        ),
      );
      expect(result.stops, hasLength(2));
      expect(result.isSolid, isFalse);
      expect(
        ColorDistance.between(
          result.stops.first.color,
          const ArgbColor(0xFFE53935),
        ),
        lessThan(2),
      );
      expect(result.toFlutter(), contains('begin: Alignment(-1.00, 0.00)'));
      expect(result.toCss(), startsWith('linear-gradient(90deg, #'));
    });

    test('three colors: the middle stop is found where it is', () {
      final frame = paintedFrame(300, 20, (x, y) {
        final t = x / 299;
        return t < 0.3
            ? lerp(0xFFE53935, 0xFFFFFFFF, t / 0.3)
            : lerp(0xFFFFFFFF, 0xFF1E88E5, (t - 0.3) / 0.7);
      });
      final result = GradientDetector.detect(
        GradientRequest(
          frame: frame,
          startX: 0,
          startY: 10,
          endX: 299,
          endY: 10,
        ),
      );
      expect(result.stops, hasLength(3));
      expect(result.stops[1].position, closeTo(0.3, 0.02));
      expect(result.maxError, lessThan(3));
    });

    test('a flat fill is solid', () {
      final frame = paintedFrame(100, 10, (x, y) => 0xFF336699);
      final result = GradientDetector.detect(
        GradientRequest(frame: frame, startX: 0, startY: 5, endX: 99, endY: 5),
      );
      expect(result.isSolid, isTrue);
    });
  });

  group('element bounds (F22)', () {
    final frame = paintedFrame(200, 300, (x, y) {
      if (x >= 20 && x < 120 && y >= 40 && y < 88) return 0xFF1E88E5;
      if (x >= 20 && x < 180 && y >= 120 && y < 200) return 0xFFE53935;
      return 0xFFFFFFFF;
    });

    test('flood fill gives the button box, and the gap between boxes', () {
      final button = RegionBounds.find(
        RegionRequest(frame: frame, x: 50, y: 60),
      );
      expect(button, const PixelRect(20, 40, 120, 88));
      final card = RegionBounds.find(
        RegionRequest(frame: frame, x: 100, y: 150),
      );
      expect(card, const PixelRect(20, 120, 180, 200));
      expect(PixelRect.gap(button, card), (0, 32));
      // 480dpi: 32px = 10.67dp.
      expect(frame.toDp(32), closeTo(10.67, 0.01));
    });
  });

  test('vivid-only sets get no surface; a dark one can be surface', () {
    final vivid = ExportPalette.assignRoles(const [
      ExportEntry(color: ArgbColor(0xFFE53935), share: 0.5),
      ExportEntry(color: ArgbColor(0xFF228AF5), share: 0.5),
    ]);
    expect(vivid.map((e) => e.role), isNot(contains(ThemeRole.surface)));
    expect(
      vivid.map((e) => e.role),
      containsAll(const [ThemeRole.primary, ThemeRole.secondary]),
    );

    final dark = ExportPalette.assignRoles(const [
      ExportEntry(color: ArgbColor(0xFF228AF5), share: 0.3),
      ExportEntry(color: ArgbColor(0xFF121212), share: 0.7),
    ]);
    expect(dark[1].role, ThemeRole.surface);
    expect(dark[0].role, ThemeRole.primary);
  });

  test('a sharp peak gets one stop, not two side by side', () {
    // red → yellow (sharp, at the middle) → blue, 400 px wide.
    const width = 400, height = 3;
    final rgba = Uint8List(width * height * 4);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final t = x / (width - 1);
        final (r, g, b) = t < 0.5
            ? (255, (510 * t).round(), 0)
            : (
                (255 * (2 - 2 * t)).round(),
                (255 * (2 - 2 * t)).round(),
                (255 * (2 * t - 1)).round(),
              );
        final o = (y * width + x) * 4;
        rgba
          ..[o] = r
          ..[o + 1] = g
          ..[o + 2] = b
          ..[o + 3] = 255;
      }
    }
    final gradient = GradientDetector.detect(
      GradientRequest(
        frame: ScreenFrame(
          width: width,
          height: height,
          densityDpi: 160,
          rgba: rgba,
        ),
        startX: 0,
        startY: 1,
        endX: width - 1,
        endY: 1,
      ),
    );
    final positions = [for (final s in gradient.stops) s.position];
    for (var i = 1; i < positions.length; i++) {
      expect(positions[i] - positions[i - 1], greaterThanOrEqualTo(0.04));
    }
    expect(
      gradient.stops.where((s) => (s.position - 0.5).abs() < 0.05),
      hasLength(1),
    );
  });
}
