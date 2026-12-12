import 'package:pic_color/core/platform/captured_screen.dart';

/// What one bubble tap produced (specs/001 data-model, BubbleState).
enum CaptureKind {
  /// A real picture of the screen.
  frozen,

  /// The picture came out (almost) all black: a `FLAG_SECURE` app, or the
  /// user shared a single app at consent time.
  blocked,
}

class CaptureOutcome {
  const CaptureOutcome({required this.kind, required this.screen});

  final CaptureKind kind;
  final CapturedScreen screen;

  bool get isFrozen => kind == CaptureKind.frozen;
}
