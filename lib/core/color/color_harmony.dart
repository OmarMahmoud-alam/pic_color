import 'argb_color.dart';
import 'color_spaces.dart';

/// Shades and harmonies of one color (F18), all in HSL.
abstract final class ColorHarmony {
  /// Nine steps from light to dark (lightness 90% … 10%), same hue and
  /// saturation, with the step nearest the color itself replaced by it.
  static List<ArgbColor> shades(ArgbColor color) {
    final hsl = ColorSpaces.toHsl(color);
    final steps = [
      for (var i = 9; i >= 1; i--)
        ColorSpaces.fromHsl(
          Hsl(hue: hsl.hue, saturation: hsl.saturation, lightness: i / 10),
        ),
    ];
    steps[nearestShade(color)] = color.opaque;
    return steps;
  }

  /// Index in [shades] that holds the color itself.
  static int nearestShade(ArgbColor color) {
    final lightness = ColorSpaces.toHsl(color).lightness;
    return (9 - (lightness * 10).round()).clamp(0, 8);
  }

  static ArgbColor complementary(ArgbColor color) => rotate(color, 180);

  static List<ArgbColor> triadic(ArgbColor color) => [
    rotate(color, 120),
    rotate(color, 240),
  ];

  static List<ArgbColor> analogous(ArgbColor color) => [
    rotate(color, -30),
    rotate(color, 30),
  ];

  static ArgbColor rotate(ArgbColor color, double degrees) {
    final hsl = ColorSpaces.toHsl(color);
    return ColorSpaces.fromHsl(
      Hsl(
        hue: (hsl.hue + degrees) % 360,
        saturation: hsl.saturation,
        lightness: hsl.lightness,
      ),
    );
  }
}
