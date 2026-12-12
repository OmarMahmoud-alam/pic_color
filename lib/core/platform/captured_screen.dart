import 'dart:typed_data';

import 'package:pic_color/core/color/screen_frame.dart';

class CapturedScreen {
  const CapturedScreen({
    required this.frame,
    this.sourcePackage,
    this.sourceLabel,
    this.sourceVersion,
  });

  /// Parses the `capture` reply (`docs/DATA.md` §4).
  factory CapturedScreen.fromMap(Map<Object?, Object?> map) {
    return CapturedScreen(
      frame: ScreenFrame(
        width: map['width']! as int,
        height: map['height']! as int,
        densityDpi: map['densityDpi']! as int,
        rgba: map['rgba']! as Uint8List,
      ),
      sourcePackage: map['sourcePackage'] as String?,
      sourceLabel: map['sourceLabel'] as String?,
      sourceVersion: map['sourceVersion'] as String?,
    );
  }

  /// [sourcePackage] of a gallery photo (F27); no app has this name.
  static const String galleryPackage = 'pic_color.gallery';

  /// [sourcePackage] of a camera frame (F26).
  static const String cameraPackage = 'pic_color.camera';

  /// A photo from inside the app (gallery or camera), not another app's
  /// screen: it has no versions to compare (F34).
  static bool isPhoto(String? package) =>
      package == galleryPackage || package == cameraPackage;

  final ScreenFrame frame;

  /// The app that was on screen; null without Usage Access.
  final String? sourcePackage;
  final String? sourceLabel;

  /// The app's `versionName` (F34); null when unknown.
  final String? sourceVersion;
}
