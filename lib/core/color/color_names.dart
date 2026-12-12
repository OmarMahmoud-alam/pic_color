import 'argb_color.dart';
import 'color_distance.dart';
import 'color_spaces.dart';
import 'reference_palettes.dart';

/// Arabic hue families, used to describe a color in words (F18).
enum HueName {
  red,
  orange,
  yellow,
  lime,
  green,
  teal,
  cyan,
  blue,
  indigo,
  purple,
  pink,
  brown,
  gray,
  black,
  white,
}

/// How light or strong a color is, added to its [HueName].
enum ToneName { plain, light, dark, pale, deep }

/// A color described in Arabic words: hue family plus tone.
class ColorDescription {
  const ColorDescription(this.hue, this.tone);

  final HueName hue;
  final ToneName tone;
}

abstract final class ColorNames {
  /// The 139 CSS named colors (CSS Color 4, without aliases such as grey).
  static const List<ReferenceColor> css = [
    ReferenceColor('aliceblue', 0xFFF0F8FF),
    ReferenceColor('antiquewhite', 0xFFFAEBD7),
    ReferenceColor('aqua', 0xFF00FFFF),
    ReferenceColor('aquamarine', 0xFF7FFFD4),
    ReferenceColor('azure', 0xFFF0FFFF),
    ReferenceColor('beige', 0xFFF5F5DC),
    ReferenceColor('bisque', 0xFFFFE4C4),
    ReferenceColor('black', 0xFF000000),
    ReferenceColor('blanchedalmond', 0xFFFFEBCD),
    ReferenceColor('blue', 0xFF0000FF),
    ReferenceColor('blueviolet', 0xFF8A2BE2),
    ReferenceColor('brown', 0xFFA52A2A),
    ReferenceColor('burlywood', 0xFFDEB887),
    ReferenceColor('cadetblue', 0xFF5F9EA0),
    ReferenceColor('chartreuse', 0xFF7FFF00),
    ReferenceColor('chocolate', 0xFFD2691E),
    ReferenceColor('coral', 0xFFFF7F50),
    ReferenceColor('cornflowerblue', 0xFF6495ED),
    ReferenceColor('cornsilk', 0xFFFFF8DC),
    ReferenceColor('crimson', 0xFFDC143C),
    ReferenceColor('darkblue', 0xFF00008B),
    ReferenceColor('darkcyan', 0xFF008B8B),
    ReferenceColor('darkgoldenrod', 0xFFB8860B),
    ReferenceColor('darkgray', 0xFFA9A9A9),
    ReferenceColor('darkgreen', 0xFF006400),
    ReferenceColor('darkkhaki', 0xFFBDB76B),
    ReferenceColor('darkmagenta', 0xFF8B008B),
    ReferenceColor('darkolivegreen', 0xFF556B2F),
    ReferenceColor('darkorange', 0xFFFF8C00),
    ReferenceColor('darkorchid', 0xFF9932CC),
    ReferenceColor('darkred', 0xFF8B0000),
    ReferenceColor('darksalmon', 0xFFE9967A),
    ReferenceColor('darkseagreen', 0xFF8FBC8F),
    ReferenceColor('darkslateblue', 0xFF483D8B),
    ReferenceColor('darkslategray', 0xFF2F4F4F),
    ReferenceColor('darkturquoise', 0xFF00CED1),
    ReferenceColor('darkviolet', 0xFF9400D3),
    ReferenceColor('deeppink', 0xFFFF1493),
    ReferenceColor('deepskyblue', 0xFF00BFFF),
    ReferenceColor('dimgray', 0xFF696969),
    ReferenceColor('dodgerblue', 0xFF1E90FF),
    ReferenceColor('firebrick', 0xFFB22222),
    ReferenceColor('floralwhite', 0xFFFFFAF0),
    ReferenceColor('forestgreen', 0xFF228B22),
    ReferenceColor('fuchsia', 0xFFFF00FF),
    ReferenceColor('gainsboro', 0xFFDCDCDC),
    ReferenceColor('ghostwhite', 0xFFF8F8FF),
    ReferenceColor('gold', 0xFFFFD700),
    ReferenceColor('goldenrod', 0xFFDAA520),
    ReferenceColor('gray', 0xFF808080),
    ReferenceColor('green', 0xFF008000),
    ReferenceColor('greenyellow', 0xFFADFF2F),
    ReferenceColor('honeydew', 0xFFF0FFF0),
    ReferenceColor('hotpink', 0xFFFF69B4),
    ReferenceColor('indianred', 0xFFCD5C5C),
    ReferenceColor('indigo', 0xFF4B0082),
    ReferenceColor('ivory', 0xFFFFFFF0),
    ReferenceColor('khaki', 0xFFF0E68C),
    ReferenceColor('lavender', 0xFFE6E6FA),
    ReferenceColor('lavenderblush', 0xFFFFF0F5),
    ReferenceColor('lawngreen', 0xFF7CFC00),
    ReferenceColor('lemonchiffon', 0xFFFFFACD),
    ReferenceColor('lightblue', 0xFFADD8E6),
    ReferenceColor('lightcoral', 0xFFF08080),
    ReferenceColor('lightcyan', 0xFFE0FFFF),
    ReferenceColor('lightgoldenrodyellow', 0xFFFAFAD2),
    ReferenceColor('lightgray', 0xFFD3D3D3),
    ReferenceColor('lightgreen', 0xFF90EE90),
    ReferenceColor('lightpink', 0xFFFFB6C1),
    ReferenceColor('lightsalmon', 0xFFFFA07A),
    ReferenceColor('lightseagreen', 0xFF20B2AA),
    ReferenceColor('lightskyblue', 0xFF87CEFA),
    ReferenceColor('lightslategray', 0xFF778899),
    ReferenceColor('lightsteelblue', 0xFFB0C4DE),
    ReferenceColor('lightyellow', 0xFFFFFFE0),
    ReferenceColor('lime', 0xFF00FF00),
    ReferenceColor('limegreen', 0xFF32CD32),
    ReferenceColor('linen', 0xFFFAF0E6),
    ReferenceColor('maroon', 0xFF800000),
    ReferenceColor('mediumaquamarine', 0xFF66CDAA),
    ReferenceColor('mediumblue', 0xFF0000CD),
    ReferenceColor('mediumorchid', 0xFFBA55D3),
    ReferenceColor('mediumpurple', 0xFF9370DB),
    ReferenceColor('mediumseagreen', 0xFF3CB371),
    ReferenceColor('mediumslateblue', 0xFF7B68EE),
    ReferenceColor('mediumspringgreen', 0xFF00FA9A),
    ReferenceColor('mediumturquoise', 0xFF48D1CC),
    ReferenceColor('mediumvioletred', 0xFFC71585),
    ReferenceColor('midnightblue', 0xFF191970),
    ReferenceColor('mintcream', 0xFFF5FFFA),
    ReferenceColor('mistyrose', 0xFFFFE4E1),
    ReferenceColor('moccasin', 0xFFFFE4B5),
    ReferenceColor('navajowhite', 0xFFFFDEAD),
    ReferenceColor('navy', 0xFF000080),
    ReferenceColor('oldlace', 0xFFFDF5E6),
    ReferenceColor('olive', 0xFF808000),
    ReferenceColor('olivedrab', 0xFF6B8E23),
    ReferenceColor('orange', 0xFFFFA500),
    ReferenceColor('orangered', 0xFFFF4500),
    ReferenceColor('orchid', 0xFFDA70D6),
    ReferenceColor('palegoldenrod', 0xFFEEE8AA),
    ReferenceColor('palegreen', 0xFF98FB98),
    ReferenceColor('paleturquoise', 0xFFAFEEEE),
    ReferenceColor('palevioletred', 0xFFDB7093),
    ReferenceColor('papayawhip', 0xFFFFEFD5),
    ReferenceColor('peachpuff', 0xFFFFDAB9),
    ReferenceColor('peru', 0xFFCD853F),
    ReferenceColor('pink', 0xFFFFC0CB),
    ReferenceColor('plum', 0xFFDDA0DD),
    ReferenceColor('powderblue', 0xFFB0E0E6),
    ReferenceColor('purple', 0xFF800080),
    ReferenceColor('rebeccapurple', 0xFF663399),
    ReferenceColor('red', 0xFFFF0000),
    ReferenceColor('rosybrown', 0xFFBC8F8F),
    ReferenceColor('royalblue', 0xFF4169E1),
    ReferenceColor('saddlebrown', 0xFF8B4513),
    ReferenceColor('salmon', 0xFFFA8072),
    ReferenceColor('sandybrown', 0xFFF4A460),
    ReferenceColor('seagreen', 0xFF2E8B57),
    ReferenceColor('seashell', 0xFFFFF5EE),
    ReferenceColor('sienna', 0xFFA0522D),
    ReferenceColor('silver', 0xFFC0C0C0),
    ReferenceColor('skyblue', 0xFF87CEEB),
    ReferenceColor('slateblue', 0xFF6A5ACD),
    ReferenceColor('slategray', 0xFF708090),
    ReferenceColor('snow', 0xFFFFFAFA),
    ReferenceColor('springgreen', 0xFF00FF7F),
    ReferenceColor('steelblue', 0xFF4682B4),
    ReferenceColor('tan', 0xFFD2B48C),
    ReferenceColor('teal', 0xFF008080),
    ReferenceColor('thistle', 0xFFD8BFD8),
    ReferenceColor('tomato', 0xFFFF6347),
    ReferenceColor('turquoise', 0xFF40E0D0),
    ReferenceColor('violet', 0xFFEE82EE),
    ReferenceColor('wheat', 0xFFF5DEB3),
    ReferenceColor('white', 0xFFFFFFFF),
    ReferenceColor('whitesmoke', 0xFFF5F5F5),
    ReferenceColor('yellow', 0xFFFFFF00),
    ReferenceColor('yellowgreen', 0xFF9ACD32),
  ];

  /// The nearest CSS name, by CIEDE2000.
  static ReferenceColor nearestCss(ArgbColor color) => nearest(color, css);

  static ReferenceColor nearestMaterial(ArgbColor color) =>
      nearest(color, ReferencePalettes.material);

  static ReferenceColor nearestTailwind(ArgbColor color) =>
      nearest(color, ReferencePalettes.tailwind);

  static ReferenceColor nearest(ArgbColor color, List<ReferenceColor> from) {
    final lab = ColorSpaces.toLab(color);
    var best = from.first;
    var bestDistance = double.infinity;
    for (final candidate in from) {
      final distance = ColorDistance.ciede2000(
        lab,
        ColorSpaces.toLab(candidate.color),
      );
      if (distance < bestDistance) {
        bestDistance = distance;
        best = candidate;
      }
    }
    return best;
  }

  /// Hue family from HSL; grays below 12% saturation, brown for dark
  /// low-lightness oranges.
  static ColorDescription describe(ArgbColor color) {
    final hsl = ColorSpaces.toHsl(color);
    final l = hsl.lightness;
    final s = hsl.saturation;
    if (l < 0.1) return const ColorDescription(HueName.black, ToneName.plain);
    if (l > 0.95) return const ColorDescription(HueName.white, ToneName.plain);
    if (s < 0.12) {
      return ColorDescription(HueName.gray, _tone(l, 1));
    }
    final h = hsl.hue;
    final family = switch (h) {
      < 15 => HueName.red,
      < 45 => l < 0.4 ? HueName.brown : HueName.orange,
      < 65 => l < 0.3 ? HueName.brown : HueName.yellow,
      < 90 => HueName.lime,
      < 150 => HueName.green,
      < 175 => HueName.teal,
      < 200 => HueName.cyan,
      < 240 => HueName.blue,
      < 260 => HueName.indigo,
      < 295 => HueName.purple,
      < 345 => HueName.pink,
      _ => HueName.red,
    };
    return ColorDescription(family, _tone(l, s));
  }

  static ToneName _tone(double lightness, double saturation) {
    if (lightness >= 0.75) return ToneName.light;
    if (lightness <= 0.3) return ToneName.dark;
    if (saturation < 0.35) return ToneName.pale;
    if (saturation > 0.85 && lightness < 0.55) return ToneName.deep;
    return ToneName.plain;
  }
}
