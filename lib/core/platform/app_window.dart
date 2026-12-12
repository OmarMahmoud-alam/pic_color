import 'dart:async';

import 'package:flutter/services.dart';

import 'captured_screen.dart';
import 'overlay_window.dart';
import 'screen_capture_service.dart';

/// The main app's stand-in for [OverlayWindow], so the inspector also runs
/// there on a gallery photo (F27). Clipboard and haptics are local; there
/// is no bubble to move and the photo does not rotate with the screen.
class AppWindow implements OverlayWindow {
  const AppWindow();

  @override
  Stream<void> get bubbleTaps => const Stream.empty();

  @override
  Stream<BubblePosition> get bubbleMoves => const Stream.empty();

  @override
  Stream<void> get configurationChanges => const Stream.empty();

  @override
  Stream<void> get stopRequests => const Stream.empty();

  @override
  Future<void> expand() async {}

  @override
  Future<void> collapse() async {}

  @override
  Future<void> moveBubble(BubblePosition position) async {}

  @override
  Future<void> setBubbleSize(int dp) async {}

  @override
  Future<void> copyToClipboard(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<void> haptic(HapticKind kind) => switch (kind) {
    HapticKind.light => HapticFeedback.lightImpact(),
    HapticKind.medium => HapticFeedback.mediumImpact(),
  };

  @override
  Future<void> openApp({String? route}) async {}

  @override
  Future<void> setShakeEnabled({required bool enabled}) async {}

  @override
  Future<void> setSpeechEnabled({required bool enabled}) async {}

  /// Gallery photos (F27) are not spoken: there is no overlay service.
  @override
  Future<void> speak(String text, String languageCode) async {}
}

/// The main app never captures the screen; photos come from the gallery.
class NoScreenCapture implements ScreenCaptureService {
  const NoScreenCapture();

  @override
  Future<CapturedScreen> capture() =>
      Future.error(UnsupportedError('No screen capture in the main app'));

  @override
  Future<void> reportFrozenShown() async {}
}
