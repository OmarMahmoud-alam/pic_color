import '../argb_color.dart';
import '../color_format.dart';
import '../contrast.dart';
import 'export_palette.dart';

/// The text formats (F15, F16); the PNG image is drawn in the app layer.
enum ExportFormat {
  flutter('Flutter', 'pic_color_theme.dart'),
  css('CSS', 'pic_color.css'),
  json('JSON', 'pic_color.json'),
  tailwind('Tailwind', 'tailwind.config.js'),
  android('colors.xml', 'colors.xml'),
  figma('Figma', 'pic_color.tokens.json');

  const ExportFormat(this.label, this.fileName);

  final String label;
  final String fileName;
}

/// Turns an [ExportPalette] into file text (docs/DATA.md §5).
abstract final class PaletteExporter {
  static String export(ExportPalette palette, ExportFormat format) =>
      switch (format) {
        ExportFormat.flutter => flutter(palette),
        ExportFormat.css => css(palette),
        ExportFormat.json => json(palette),
        ExportFormat.tailwind => tailwind(palette),
        ExportFormat.android => android(palette),
        ExportFormat.figma => figma(palette),
      };

  /// Name per entry: its role, else `extraN`.
  static List<(String, ExportEntry)> named(ExportPalette palette) {
    var extra = 0;
    return [
      for (final entry in palette.entries)
        (entry.role?.name ?? 'extra${++extra}', entry),
    ];
  }

  static String flutter(ExportPalette palette) {
    final light = palette.isLight;
    final scheme = StringBuffer(
      'const picColorScheme = ColorScheme.${light ? 'light' : 'dark'}(\n',
    );
    for (final role in ThemeRole.values) {
      final color = palette.colorOf(role);
      if (color == null) continue;
      final on = 'on${role.name[0].toUpperCase()}${role.name.substring(1)}';
      scheme
        ..writeln('  ${role.name}: ${_dartColor(color)},')
        ..writeln('  $on: ${_dartColor(Contrast.bestTextOn(color))},');
    }
    scheme.writeln(');');

    final extras = named(palette).where((n) => n.$2.role == null).toList();
    final out = StringBuffer()
      ..writeln('// ${palette.name}. Made with Pic Color.')
      ..writeln("import 'package:flutter/material.dart';")
      ..writeln()
      ..write(scheme);
    if (extras.isEmpty) {
      out
        ..writeln()
        ..writeln('final picColorTheme = ThemeData(')
        ..writeln('  colorScheme: picColorScheme,')
        ..writeln('  useMaterial3: true,')
        ..writeln(');');
      return out.toString();
    }
    final names = [for (final (name, _) in extras) name];
    out
      ..writeln()
      ..writeln('/// Colors without a Material role.')
      ..writeln('@immutable')
      ..writeln('class PicColors extends ThemeExtension<PicColors> {')
      ..writeln('  const PicColors({')
      ..writeAll([for (final n in names) '    required this.$n,\n'])
      ..writeln('  });')
      ..writeln()
      ..writeAll([for (final n in names) '  final Color $n;\n'])
      ..writeln()
      ..writeln('  @override')
      ..writeln(
        '  PicColors copyWith({${names.map((n) => 'Color? $n').join(', ')}}) =>',
      )
      ..writeln('      PicColors(')
      ..writeAll([for (final n in names) '        $n: $n ?? this.$n,\n'])
      ..writeln('      );')
      ..writeln()
      ..writeln('  @override')
      ..writeln('  PicColors lerp(PicColors? other, double t) {')
      ..writeln('    if (other == null) return this;')
      ..writeln('    return PicColors(')
      ..writeAll([
        for (final n in names) '      $n: Color.lerp($n, other.$n, t)!,\n',
      ])
      ..writeln('    );')
      ..writeln('  }')
      ..writeln('}')
      ..writeln()
      ..writeln('final picColorTheme = ThemeData(')
      ..writeln('  colorScheme: picColorScheme,')
      ..writeln('  useMaterial3: true,')
      ..writeln('  extensions: const [')
      ..writeln('    PicColors(')
      ..writeAll([
        for (final (n, e) in extras) '      $n: ${_dartColor(e.color)},\n',
      ])
      ..writeln('    ),')
      ..writeln('  ],')
      ..writeln(');');
    return out.toString();
  }

  static String css(ExportPalette palette) {
    final out = StringBuffer(':root {\n');
    for (final (name, entry) in named(palette)) {
      out.writeln('  --pc-$name: ${ColorFormatter.hex(entry.color)};');
    }
    return (out..writeln('}')).toString();
  }

  static String json(ExportPalette palette) {
    final rows = [
      for (final (name, entry) in named(palette))
        '    { "role": "$name", "hex": "${ColorFormatter.hex(entry.color)}", '
            '"share": ${_share(entry.share)} }',
    ];
    final source = palette.source == null
        ? 'null'
        : '"${_escape(palette.source!)}"';
    return '{\n'
        '  "name": "${_escape(palette.name)}",\n'
        '  "source": $source,\n'
        '  "colors": [\n${rows.join(',\n')}\n  ]\n'
        '}\n';
  }

  /// Design Tokens (DTCG) JSON, which Figma imports as color variables
  /// (F33). Each color carries sRGB components and its hex.
  static String figma(ExportPalette palette) {
    final rows = [
      for (final (name, entry) in named(palette))
        '    "$name": {\n'
            '      "\$type": "color",\n'
            '      "\$value": {\n'
            '        "colorSpace": "srgb",\n'
            '        "components": [${_unit(entry.color.red)}, '
            '${_unit(entry.color.green)}, ${_unit(entry.color.blue)}],\n'
            '        "alpha": 1,\n'
            '        "hex": "${ColorFormatter.hex(entry.color)}"\n'
            '      }\n'
            '    }',
    ];
    return '{\n'
        '  "${_escape(palette.name)}": {\n'
        '${rows.join(',\n')}\n'
        '  }\n'
        '}\n';
  }

  static String _unit(int channel) => (channel / 255)
      .toStringAsFixed(4)
      .replaceFirst(RegExp(r'0+\$'), '')
      .replaceFirst(RegExp(r'\.\$'), '');

  static String tailwind(ExportPalette palette) {
    final rows = [
      for (final (name, entry) in named(palette))
        "          $name: '${ColorFormatter.hex(entry.color)}',",
    ];
    return 'module.exports = {\n'
        '  theme: {\n'
        '    extend: {\n'
        '      colors: {\n'
        '${rows.join('\n')}\n'
        '      },\n'
        '    },\n'
        '  },\n'
        '};\n';
  }

  static String android(ExportPalette palette) {
    final rows = [
      for (final (name, entry) in named(palette))
        '    <color name="$name">#${_argbHex(entry.color)}</color>',
    ];
    return '<?xml version="1.0" encoding="utf-8"?>\n'
        '<resources>\n${rows.join('\n')}\n</resources>\n';
  }

  static String _dartColor(ArgbColor color) => 'Color(0x${_argbHex(color)})';

  static String _argbHex(ArgbColor color) =>
      color.value.toRadixString(16).padLeft(8, '0').toUpperCase();

  static String _share(double share) =>
      ((share * 1000).round() / 1000).toString();

  static String _escape(String text) =>
      text.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
}
