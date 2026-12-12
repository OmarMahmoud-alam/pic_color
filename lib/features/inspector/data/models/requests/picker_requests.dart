import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/platform/captured_screen.dart';

/// Puts [text] on the clipboard, with a light haptic.
class CopyColorRequest {
  const CopyColorRequest(this.text);

  final String text;
}

/// Saves the picked pixel of [screen] to the library (F04).
class SavePickRequest {
  const SavePickRequest({
    required this.screen,
    required this.x,
    required this.y,
  });

  final CapturedScreen screen;
  final int x;
  final int y;
}

/// Records a picked color in the history (F09), saved or not.
class PickHistoryRequest {
  const PickHistoryRequest({required this.color, this.sourcePackage});

  final ArgbColor color;
  final String? sourcePackage;
}

/// F24: the color's name, said in [languageCode] if the user turned
/// speech on.
class SpeakColorRequest {
  const SpeakColorRequest({required this.text, required this.languageCode});

  final String text;
  final String languageCode;
}
