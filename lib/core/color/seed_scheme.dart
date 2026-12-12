import 'package:material_color_utilities/material_color_utilities.dart';

import 'argb_color.dart';

/// A Material 3 scheme grown from one color (F20): the same tonal-spot
/// algorithm and roles as Flutter's `ColorScheme.fromSeed`, so the export
/// matches what Flutter would build.
class SeedScheme {
  SeedScheme._(this.seed, this.light, this.dark, this.palettes);

  factory SeedScheme.from(ArgbColor seed) {
    final hct = Hct.fromInt(seed.opaque.value);
    Map<String, ArgbColor> build({required bool isDark}) {
      final scheme = SchemeTonalSpot(
        sourceColorHct: hct,
        isDark: isDark,
        contrastLevel: 0,
      );
      return {
        for (final (name, color) in _roles)
          name: ArgbColor(color.getArgb(scheme)),
      };
    }

    final light = SchemeTonalSpot(
      sourceColorHct: hct,
      isDark: false,
      contrastLevel: 0,
    );
    return SeedScheme._(
      seed.opaque,
      build(isDark: false),
      build(isDark: true),
      {
        'primary': _tones(light.primaryPalette),
        'secondary': _tones(light.secondaryPalette),
        'tertiary': _tones(light.tertiaryPalette),
        'neutral': _tones(light.neutralPalette),
      },
    );
  }

  final ArgbColor seed;

  /// Role name → color, in `ColorScheme` field order.
  final Map<String, ArgbColor> light;
  final Map<String, ArgbColor> dark;

  /// Palette name → the colors at [tones].
  final Map<String, List<ArgbColor>> palettes;

  static const List<int> tones = [
    0,
    10,
    20,
    30,
    40,
    50,
    60,
    70,
    80,
    90,
    95,
    99,
    100,
  ];

  static List<ArgbColor> _tones(TonalPalette palette) => [
    for (final tone in tones) ArgbColor(palette.get(tone)),
  ];

  /// The roles `ColorScheme` takes, by its field names.
  static final List<(String, DynamicColor)> _roles = [
    ('primary', MaterialDynamicColors.primary),
    ('onPrimary', MaterialDynamicColors.onPrimary),
    ('primaryContainer', MaterialDynamicColors.primaryContainer),
    ('onPrimaryContainer', MaterialDynamicColors.onPrimaryContainer),
    ('secondary', MaterialDynamicColors.secondary),
    ('onSecondary', MaterialDynamicColors.onSecondary),
    ('secondaryContainer', MaterialDynamicColors.secondaryContainer),
    ('onSecondaryContainer', MaterialDynamicColors.onSecondaryContainer),
    ('tertiary', MaterialDynamicColors.tertiary),
    ('onTertiary', MaterialDynamicColors.onTertiary),
    ('tertiaryContainer', MaterialDynamicColors.tertiaryContainer),
    ('onTertiaryContainer', MaterialDynamicColors.onTertiaryContainer),
    ('error', MaterialDynamicColors.error),
    ('onError', MaterialDynamicColors.onError),
    ('errorContainer', MaterialDynamicColors.errorContainer),
    ('onErrorContainer', MaterialDynamicColors.onErrorContainer),
    ('surface', MaterialDynamicColors.surface),
    ('onSurface', MaterialDynamicColors.onSurface),
    ('surfaceContainerHighest', MaterialDynamicColors.surfaceContainerHighest),
    ('onSurfaceVariant', MaterialDynamicColors.onSurfaceVariant),
    ('outline', MaterialDynamicColors.outline),
    ('outlineVariant', MaterialDynamicColors.outlineVariant),
    ('inverseSurface', MaterialDynamicColors.inverseSurface),
    ('onInverseSurface', MaterialDynamicColors.inverseOnSurface),
    ('inversePrimary', MaterialDynamicColors.inversePrimary),
    ('shadow', MaterialDynamicColors.shadow),
    ('scrim', MaterialDynamicColors.scrim),
    ('surfaceTint', MaterialDynamicColors.primary),
  ];

  /// A Dart file with both schemes spelled out, no package needed.
  String toFlutter() {
    String scheme(
      String name,
      String brightness,
      Map<String, ArgbColor> roles,
    ) {
      final out = StringBuffer('const $name = ColorScheme(\n')
        ..writeln('  brightness: Brightness.$brightness,');
      roles.forEach((role, color) {
        final hex = color.value.toRadixString(16).padLeft(8, '0').toUpperCase();
        out.writeln('  $role: Color(0x$hex),');
      });
      return (out..writeln(');')).toString();
    }

    final seedHex = seed.value.toRadixString(16).padLeft(8, '0').toUpperCase();
    return '// Material 3 scheme from seed 0x$seedHex (tonal spot).\n'
        '// Same as ColorScheme.fromSeed(seedColor: Color(0x$seedHex)).\n'
        "import 'package:flutter/material.dart';\n\n"
        '${scheme('picLightScheme', 'light', light)}\n'
        '${scheme('picDarkScheme', 'dark', dark)}\n'
        'final picLightTheme = ThemeData(colorScheme: picLightScheme, useMaterial3: true);\n'
        'final picDarkTheme = ThemeData(colorScheme: picDarkScheme, useMaterial3: true);\n';
  }
}
