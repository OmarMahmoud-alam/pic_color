import 'dart:math' as math;

import 'argb_color.dart';
import 'color_spaces.dart';

enum MoodWarmth { warm, cool, neutral }

enum MoodEnergy { calm, vivid }

enum MoodLight { light, dark, balanced }

/// What a palette feels like (F38), from HSL weighted by how much of the
/// screen each color covers. No AI, just averages.
class PaletteMood {
  const PaletteMood({
    required this.warmth,
    required this.energy,
    required this.light,
  });

  final MoodWarmth warmth;
  final MoodEnergy energy;
  final MoodLight light;

  /// [colors] with their share of the screen (any positive weights).
  factory PaletteMood.of(List<(ArgbColor, double)> colors) {
    var total = 0.0, warmth = 0.0, colorful = 0.0;
    var saturation = 0.0, lightness = 0.0;
    for (final (color, share) in colors) {
      final hsl = ColorSpaces.toHsl(color);
      total += share;
      saturation += hsl.saturation * share;
      lightness += hsl.lightness * share;
      // Hue only counts as much as the color is actually colorful.
      final chroma = hsl.saturation * (1 - (2 * hsl.lightness - 1).abs());
      // +1 at orange (30°), −1 at blue (210°).
      warmth += math.cos((hsl.hue - 30) * math.pi / 180) * chroma * share;
      colorful += chroma * share;
    }
    if (total == 0) {
      return const PaletteMood(
        warmth: MoodWarmth.neutral,
        energy: MoodEnergy.calm,
        light: MoodLight.balanced,
      );
    }
    final hue = colorful < 0.05 * total ? 0.0 : warmth / colorful;
    final s = saturation / total;
    final l = lightness / total;
    return PaletteMood(
      warmth: hue > 0.25
          ? MoodWarmth.warm
          : hue < -0.25
          ? MoodWarmth.cool
          : MoodWarmth.neutral,
      energy: s > 0.55 ? MoodEnergy.vivid : MoodEnergy.calm,
      light: l > 0.6
          ? MoodLight.light
          : l < 0.4
          ? MoodLight.dark
          : MoodLight.balanced,
    );
  }
}
