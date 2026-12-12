import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_color_utilities/material_color_utilities.dart'
    show Hct;
import 'package:pic_color/core/color/color.dart';

ExportPalette _twitter() => ExportPalette.withRoles(
  name: 'Twitter',
  entries: const [
    ExportEntry(color: ArgbColor(0xFFF5F4FA), share: 0.71),
    ExportEntry(color: ArgbColor(0xFF1D9DF2), share: 0.12),
    ExportEntry(color: ArgbColor(0xFF14171A), share: 0.1),
    ExportEntry(color: ArgbColor(0xFFE0245E), share: 0.07),
  ],
);

void main() {
  group('color vision (F25)', () {
    test('matrices are Machado 2009 at severity 1.0', () {
      expect(ColorVision.protanopia.matrix.take(3), [
        0.152286,
        1.052583,
        -0.204868,
      ]);
      expect(ColorVision.deuteranopia.matrix[4], 0.672501);
      expect(ColorVision.tritanopia.matrix.skip(6), [
        0.004733,
        0.691367,
        0.303900,
      ]);
    });

    test('whites and greys stay; red loses its redness', () {
      for (final vision in ColorVision.values) {
        expect(
          vision.simulate(const ArgbColor(0xFFFFFFFF)),
          const ArgbColor(0xFFFFFFFF),
          reason: vision.name,
        );
        final grey = vision.simulate(const ArgbColor(0xFF808080));
        expect((grey.red - 0x80).abs(), lessThanOrEqualTo(1));
      }
      // Protanopes see pure red as a dark olive.
      final red = ColorVision.protanopia.simulate(const ArgbColor(0xFFFF0000));
      expect(red.red, inInclusiveRange(105, 112));
      expect(red.green, inInclusiveRange(92, 99));
      expect(red.blue, 0);
      final grey = ColorVision.achromatopsia.simulate(
        const ArgbColor(0xFF1D9DF2),
      );
      expect(grey.red == grey.green && grey.green == grey.blue, isTrue);
    });

    test('the filter matrix is 5×4 and keeps alpha', () {
      final m = ColorVision.deuteranopia.filterMatrix;
      expect(m, hasLength(20));
      expect(m.sublist(15), [0, 0, 0, 1, 0]);
    });
  });

  test('dark mode (F35): surface goes dark, hues stay, all AA', () {
    final light = _twitter();
    final dark = DarkMode.of(light);
    final surface = dark.colorOf(ThemeRole.surface)!;
    expect(Contrast.relativeLuminance(surface), lessThan(0.02));
    expect(dark.isLight, isFalse);
    for (final (i, entry) in dark.entries.indexed) {
      expect(entry.role, light.entries[i].role);
      if (entry.role == ThemeRole.surface) continue;
      expect(
        Contrast.between(entry.color, surface).passesAaNormal,
        isTrue,
        reason: ColorFormatter.hex(entry.color),
      );
    }
    final blue = Hct.fromInt(light.entries[1].color.value);
    final darkBlue = Hct.fromInt(dark.entries[1].color.value);
    expect((blue.hue - darkBlue.hue).abs(), lessThan(3));
  });

  test('mood (F38)', () {
    final warm = PaletteMood.of(const [
      (ArgbColor(0xFFE53935), 0.5),
      (ArgbColor(0xFFFF9800), 0.5),
    ]);
    expect(warm.warmth, MoodWarmth.warm);
    expect(warm.energy, MoodEnergy.vivid);

    final pastel = PaletteMood.of(const [
      (ArgbColor(0xFFDCEBF7), 0.6),
      (ArgbColor(0xFFB3CDE0), 0.4),
    ]);
    expect(pastel.warmth, MoodWarmth.cool);
    expect(pastel.light, MoodLight.light);

    final greys = PaletteMood.of(const [
      (ArgbColor(0xFF121212), 0.8),
      (ArgbColor(0xFF333333), 0.2),
    ]);
    expect(greys.warmth, MoodWarmth.neutral);
    expect(greys.energy, MoodEnergy.calm);
    expect(greys.light, MoodLight.dark);
  });

  test('figma tokens (F33) are DTCG JSON', () {
    final text = PaletteExporter.export(_twitter(), ExportFormat.figma);
    final json = jsonDecode(text) as Map<String, Object?>;
    final group = json['Twitter']! as Map<String, Object?>;
    final primary = group['primary']! as Map<String, Object?>;
    expect(primary[r'$type'], 'color');
    final value = primary[r'$value']! as Map<String, Object?>;
    expect(value['hex'], '#1D9DF2');
    expect(value['components'], [0.1137, 0.6157, 0.949]);
  });

  test('ase (F33): header, group, swatches read back', () {
    final bytes = AseEncoder.encode(_twitter());
    final data = ByteData.sublistView(bytes);
    expect(ascii.decode(bytes.sublist(0, 4)), 'ASEF');
    expect(data.getUint16(4), 1);
    expect(data.getUint32(8), 4 + 2);

    var o = 12;
    expect(data.getUint16(o), 0xC001);
    o += 2;
    o += 4 + data.getUint32(o);

    // First swatch: surface #F5F4FA.
    expect(data.getUint16(o), 0x0001);
    final length = data.getUint32(o + 2);
    final body = o + 6;
    final nameUnits = data.getUint16(body);
    final name = String.fromCharCodes([
      for (var i = 0; i < nameUnits - 1; i++) data.getUint16(body + 2 + i * 2),
    ]);
    expect(name, '#F5F4FA surface');
    final model = body + 2 + nameUnits * 2;
    expect(ascii.decode(bytes.sublist(model, model + 4)), 'RGB ');
    expect(data.getFloat32(model + 4), closeTo(0xF5 / 255, 1e-6));
    expect(length, 2 + nameUnits * 2 + 4 + 12 + 2);

    // Ends with the group end and a zero length.
    expect(data.getUint16(bytes.length - 6), 0xC002);
    expect(data.getUint32(bytes.length - 4), 0);
  });
}
