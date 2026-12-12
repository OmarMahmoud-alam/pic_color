part of 'picker_cubit.dart';

/// How a color reads as text on a background: WCAG normal-text levels.
enum ContrastGrade { aaa, aa, fail }

class PickerState {
  /// The picked pixel, in frame pixels.
  final int x;
  final int y;
  final ArgbColor color;

  /// [PickerCubit.loupeCells]² colors around the pixel, row by row; null
  /// outside the frame.
  final List<ArgbColor?> grid;
  final ColorFormat format;
  final int frameWidth;
  final int frameHeight;

  /// The text last put on the clipboard; cleared once the pixel changes.
  final String? copiedText;

  /// Saving this pixel to the library; reset once the pixel changes.
  final RequestStatus saveStatus;

  const PickerState({
    required this.x,
    required this.y,
    required this.color,
    required this.grid,
    required this.frameWidth,
    required this.frameHeight,
    this.format = ColorFormat.hex,
    this.copiedText,
    this.saveStatus = RequestStatus.initial,
  });

  static const ArgbColor _white = ArgbColor(0xFFFFFFFF);
  static const ArgbColor _black = ArgbColor(0xFF000000);

  /// The color in the chosen format, e.g. `#FF6B35`.
  String get value => ColorFormatter.format(color, format);

  String valueIn(ColorFormat other) => ColorFormatter.format(color, other);

  /// The formats listed under the main value.
  List<ColorFormat> get otherFormats =>
      ColorFormat.values.where((other) => other != format).toList();

  bool get justCopied => copiedText == value;

  ContrastResult get onWhite => Contrast.between(_white, color.opaque);
  ContrastResult get onBlack => Contrast.between(_black, color.opaque);

  static ContrastGrade gradeOf(ContrastResult result) {
    if (result.passesAaaNormal) return ContrastGrade.aaa;
    if (result.passesAaNormal) return ContrastGrade.aa;
    return ContrastGrade.fail;
  }

  /// The panel moves to the top while the finger works in the lower part,
  /// so it never covers the pixel being picked.
  bool get panelOnTop => y > frameHeight * 0.5;

  PickerState copyWith({
    int? x,
    int? y,
    ArgbColor? color,
    List<ArgbColor?>? grid,
    ColorFormat? format,
    String? copiedText,
    bool clearCopied = false,
    RequestStatus? saveStatus,
  }) {
    return PickerState(
      x: x ?? this.x,
      y: y ?? this.y,
      color: color ?? this.color,
      grid: grid ?? this.grid,
      frameWidth: frameWidth,
      frameHeight: frameHeight,
      format: format ?? this.format,
      copiedText: clearCopied ? null : copiedText ?? this.copiedText,
      saveStatus: saveStatus ?? this.saveStatus,
    );
  }
}
