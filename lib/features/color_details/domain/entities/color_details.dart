import 'package:pic_color/core/color/color.dart';

/// Everything F18–F20 shows about one color, worked out once.
class ColorDetails {
  const ColorDetails({
    required this.color,
    required this.description,
    required this.css,
    required this.material,
    required this.tailwind,
    required this.shades,
    required this.shadeIndex,
    required this.complementary,
    required this.triadic,
    required this.analogous,
    required this.seed,
  });

  factory ColorDetails.of(ArgbColor color) => ColorDetails(
    color: color,
    description: ColorNames.describe(color),
    css: ColorNames.nearestCss(color),
    material: ColorNames.nearestMaterial(color),
    tailwind: ColorNames.nearestTailwind(color),
    shades: ColorHarmony.shades(color),
    shadeIndex: ColorHarmony.nearestShade(color),
    complementary: ColorHarmony.complementary(color),
    triadic: ColorHarmony.triadic(color),
    analogous: ColorHarmony.analogous(color),
    seed: SeedScheme.from(color),
  );

  final ArgbColor color;
  final ColorDescription description;
  final ReferenceColor css;
  final ReferenceColor material;
  final ReferenceColor tailwind;
  final List<ArgbColor> shades;
  final int shadeIndex;
  final ArgbColor complementary;
  final List<ArgbColor> triadic;
  final List<ArgbColor> analogous;
  final SeedScheme seed;

  /// ΔE00 from the color to [reference].
  double distanceTo(ReferenceColor reference) =>
      ColorDistance.ciede2000Between(color, reference.color);
}
