import 'argb_color.dart';
import 'color_spaces.dart';

enum ColorFormat {
  hex('HEX'),
  rgb('RGB'),
  hsl('HSL'),
  flutter('Flutter'),
  android('Android');

  const ColorFormat(this.label);

  /// Shown next to the value; the same in every language.
  final String label;
}

abstract final class ColorFormatter {
  static String format(ArgbColor color, ColorFormat format) => switch (format) {
    ColorFormat.hex => hex(color),
    ColorFormat.rgb => 'rgb(${color.red}, ${color.green}, ${color.blue})',
    ColorFormat.hsl => _hsl(color),
    ColorFormat.flutter => 'Color(0x${_argbDigits(color)})',
    ColorFormat.android => '#${_argbDigits(color)}',
  };

  /// `#RRGGBB`, or CSS-style `#RRGGBBAA` when not opaque.
  static String hex(ArgbColor color) {
    final alpha = color.isOpaque ? '' : _byte(color.alpha);
    return '#${rgbDigits(color)}$alpha';
  }

  /// `RRGGBB` uppercase — also the searchable `hex` column in the database.
  static String rgbDigits(ArgbColor color) =>
      color.rgb.toRadixString(16).padLeft(6, '0').toUpperCase();

  /// Accepts `#RGB`, `RGB`, `#RRGGBB` or `RRGGBB` (any case); null otherwise.
  static ArgbColor? parseHex(String input) {
    var digits = input.trim();
    if (digits.startsWith('#')) digits = digits.substring(1);
    if (!_hexDigits.hasMatch(digits)) return null;
    if (digits.length == 3) {
      digits = digits.split('').map((d) => '$d$d').join();
    }
    if (digits.length != 6) return null;
    return ArgbColor(0xFF000000 | int.parse(digits, radix: 16));
  }

  static final RegExp _hexDigits = RegExp(r'^[0-9a-fA-F]+$');

  static String _hsl(ArgbColor color) {
    final hsl = ColorSpaces.toHsl(color);
    final hue = hsl.hue.round() % 360;
    final saturation = (hsl.saturation * 100).round();
    final lightness = (hsl.lightness * 100).round();
    return 'hsl($hue, $saturation%, $lightness%)';
  }

  static String _argbDigits(ArgbColor color) =>
      '${_byte(color.alpha)}${rgbDigits(color)}';

  static String _byte(int value) =>
      value.toRadixString(16).padLeft(2, '0').toUpperCase();
}
