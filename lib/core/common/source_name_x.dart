import 'package:flutter/widgets.dart';

import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/translate/translate.dart';

/// Where a saved color came from, for display: the app's label, "gallery
/// photo" (F27), "camera" (F26), or "unknown".
extension SourceNameX on BuildContext {
  String sourceName({String? package, String? label}) {
    if (package == CapturedScreen.galleryPackage) return tr.sourceGallery;
    if (package == CapturedScreen.cameraPackage) return tr.sourceCamera;
    return label ?? tr.libraryUnknownApp;
  }
}
