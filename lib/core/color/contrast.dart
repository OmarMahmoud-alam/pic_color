import 'argb_color.dart';
import 'color_spaces.dart';

/// WCAG 2.x contrast between two opaque colors.
class ContrastResult {
  const ContrastResult(this.ratio);

  /// 1–21.
  final double ratio;

  static const double _aaNormal = 4.5;
  static const double _aaLarge = 3;
  static const double _aaaNormal = 7;

  bool get passesAaNormal => ratio >= _aaNormal;
  bool get passesAaLarge => ratio >= _aaLarge;
  bool get passesAaaNormal => ratio >= _aaaNormal;
  bool get passesAaaLarge => ratio >= _aaNormal;

  /// Non-text UI components and graphics (WCAG 1.4.11).
  bool get passesUi => ratio >= _aaLarge;

  /// "4.83:1". Cut, not rounded, like WebAIM: 4.479 must not read 4.48
  /// and certainly not pass as 4.5.
  String get label => '${((ratio * 100).floor() / 100).toStringAsFixed(2)}:1';
}

abstract final class Contrast {
  static ContrastResult between(ArgbColor foreground, ArgbColor background) {
    final first = relativeLuminance(foreground);
    final second = relativeLuminance(background);
    final lighter = first > second ? first : second;
    final darker = first > second ? second : first;
    return ContrastResult((lighter + 0.05) / (darker + 0.05));
  }

  static double relativeLuminance(ArgbColor color) =>
      0.2126 * ColorSpaces.linearize(color.red) +
      0.7152 * ColorSpaces.linearize(color.green) +
      0.0722 * ColorSpaces.linearize(color.blue);

  /// The text color nearest to [foreground] that reaches [minRatio] on
  /// [background], changing only its HSL lightness; null when even black or
  /// white cannot. [foreground] itself when it already passes.
  static ArgbColor? nearestPassing(
    ArgbColor foreground,
    ArgbColor background, {
    double minRatio = 4.5,
  }) {
    final base = foreground.opaque;
    final back = background.opaque;
    if (between(base, back).ratio >= minRatio) return base;
    final hsl = ColorSpaces.toHsl(base);
    for (var step = 1; step <= 200; step++) {
      final delta = step / 200;
      ArgbColor? best;
      var bestRatio = 0.0;
      for (final lightness in [hsl.lightness - delta, hsl.lightness + delta]) {
        if (lightness < 0 || lightness > 1) continue;
        final candidate = ColorSpaces.fromHsl(
          Hsl(hue: hsl.hue, saturation: hsl.saturation, lightness: lightness),
        );
        final ratio = between(candidate, back).ratio;
        if (ratio >= minRatio && ratio > bestRatio) {
          best = candidate;
          bestRatio = ratio;
        }
      }
      if (best != null) return best;
    }
    return null;
  }

  static const ArgbColor _white = ArgbColor(0xFFFFFFFF);
  static const ArgbColor _black = ArgbColor(0xFF000000);

  /// Black or white, whichever reads better on [background] (`on*` roles).
  static ArgbColor bestTextOn(ArgbColor background) {
    final onWhite = between(_white, background).ratio;
    final onBlack = between(_black, background).ratio;
    return onWhite >= onBlack ? _white : _black;
  }
}
