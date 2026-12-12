import 'package:pic_color/core/color/color.dart';

/// `settings.bubbleSize` (docs/DATA.md §3).
enum BubbleSize {
  small(48),
  medium(56),
  large(64);

  const BubbleSize(this.dp);

  final int dp;
}

/// Everything under `settings.*` in docs/DATA.md §3, read at once.
class AppSettings {
  const AppSettings({
    this.format = ColorFormat.hex,
    this.bubbleSize = BubbleSize.medium,
    this.haptics = true,
    this.paletteSize = defaultPaletteSize,
    this.reopenLastMode = true,
    this.shakeToCapture = false,
    this.speakColor = false,
  });

  static const int minPaletteSize = 4;
  static const int maxPaletteSize = 12;
  static const int defaultPaletteSize = 8;

  final ColorFormat format;
  final BubbleSize bubbleSize;
  final bool haptics;
  final int paletteSize;
  final bool reopenLastMode;

  /// F32: a shake captures like a bubble tap. Off until turned on.
  final bool shakeToCapture;

  /// F24: the eyedropper speaks the color name. Off until turned on.
  final bool speakColor;

  AppSettings copyWith({
    ColorFormat? format,
    BubbleSize? bubbleSize,
    bool? haptics,
    int? paletteSize,
    bool? reopenLastMode,
    bool? shakeToCapture,
    bool? speakColor,
  }) {
    return AppSettings(
      format: format ?? this.format,
      bubbleSize: bubbleSize ?? this.bubbleSize,
      haptics: haptics ?? this.haptics,
      paletteSize: (paletteSize ?? this.paletteSize).clamp(
        minPaletteSize,
        maxPaletteSize,
      ),
      reopenLastMode: reopenLastMode ?? this.reopenLastMode,
      shakeToCapture: shakeToCapture ?? this.shakeToCapture,
      speakColor: speakColor ?? this.speakColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.format == format &&
      other.bubbleSize == bubbleSize &&
      other.haptics == haptics &&
      other.paletteSize == paletteSize &&
      other.reopenLastMode == reopenLastMode &&
      other.shakeToCapture == shakeToCapture &&
      other.speakColor == speakColor;

  @override
  int get hashCode => Object.hash(
    format,
    bubbleSize,
    haptics,
    paletteSize,
    reopenLastMode,
    shakeToCapture,
    speakColor,
  );
}
