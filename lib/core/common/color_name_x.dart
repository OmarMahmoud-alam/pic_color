import 'package:flutter/widgets.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/translate/translate.dart';

/// A color's plain name in the app's language: "أزرق فاتح", "light blue".
extension ColorNameX on BuildContext {
  String colorName(ArgbColor color) {
    final description = ColorNames.describe(color);
    final hue = switch (description.hue) {
      HueName.red => tr.colorHueRed,
      HueName.orange => tr.colorHueOrange,
      HueName.yellow => tr.colorHueYellow,
      HueName.lime => tr.colorHueLime,
      HueName.green => tr.colorHueGreen,
      HueName.teal => tr.colorHueTeal,
      HueName.cyan => tr.colorHueCyan,
      HueName.blue => tr.colorHueBlue,
      HueName.indigo => tr.colorHueIndigo,
      HueName.purple => tr.colorHuePurple,
      HueName.pink => tr.colorHuePink,
      HueName.brown => tr.colorHueBrown,
      HueName.gray => tr.colorHueGray,
      HueName.black => tr.colorHueBlack,
      HueName.white => tr.colorHueWhite,
    };
    final tone = switch (description.tone) {
      ToneName.light => tr.colorToneLight,
      ToneName.dark => tr.colorToneDark,
      ToneName.pale => tr.colorTonePale,
      ToneName.deep => tr.colorToneDeep,
      ToneName.plain => null,
    };
    if (tone == null) return hue;
    // Arabic puts the tone after the hue ("أزرق فاتح"), English before it.
    return Localizations.localeOf(this).languageCode == 'ar'
        ? '$hue $tone'
        : '$tone $hue';
  }
}
