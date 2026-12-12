part of 'tools_cubit.dart';

enum ToolKind { gradient, ruler, grid, vision }

typedef PixelPoint = (int, int);

class ToolsState {
  final ToolKind tool;
  final int frameWidth;
  final int frameHeight;
  final int densityDpi;

  /// The dragged line, in frame pixels (gradient, or the free ruler).
  final PixelPoint? lineStart;
  final PixelPoint? lineEnd;

  final DetectedGradient? gradient;
  final RequestStatus gradientStatus;

  /// Ruler: up to two elements.
  final List<PixelRect> boxes;

  /// Grid: cell side in dp, and line opacity.
  final int gridStep;
  final double gridOpacity;

  /// The gradient code was copied; cleared by a new line.
  final bool copied;

  /// Vision tool (F25): the simulated deficiency, and the last tapped
  /// pixel's real color.
  final ColorVision vision;
  final ArgbColor? probe;

  static const List<int> gridSteps = [4, 8, 16];

  const ToolsState({
    required this.frameWidth,
    required this.frameHeight,
    required this.densityDpi,
    this.tool = ToolKind.gradient,
    this.lineStart,
    this.lineEnd,
    this.gradient,
    this.gradientStatus = RequestStatus.initial,
    this.boxes = const [],
    this.gridStep = 8,
    this.gridOpacity = 0.35,
    this.copied = false,
    this.vision = ColorVision.protanopia,
    this.probe,
  });

  /// A new tool starts clean; grid settings stay.
  factory ToolsState.reset(ToolsState old, ToolKind tool) => ToolsState(
    frameWidth: old.frameWidth,
    frameHeight: old.frameHeight,
    densityDpi: old.densityDpi,
    tool: tool,
    gridStep: old.gridStep,
    gridOpacity: old.gridOpacity,
    vision: old.vision,
  );

  /// F22: `px / (densityDpi / 160)`.
  double toDp(num px) => px * 160 / densityDpi;

  /// Grid cell side in frame pixels.
  double get gridPixels => gridStep * densityDpi / 160;

  static String _number(double value) => value == value.roundToDouble()
      ? '${value.round()}'
      : value.toStringAsFixed(1);

  /// `12.5 dp`, isolated left-to-right so Arabic text keeps its order.
  static String _dp(double value) => '\u2066${_number(value)} dp\u2069';

  bool get hasLine =>
      lineStart != null && lineEnd != null && lineStart != lineEnd;

  /// The visions offered, without `normal`.
  static const List<ColorVision> visions = [
    ColorVision.protanopia,
    ColorVision.deuteranopia,
    ColorVision.tritanopia,
    ColorVision.achromatopsia,
  ];

  static String visionKey(ColorVision vision) => switch (vision) {
    ColorVision.protanopia => LocaleKeys.visionProtanopia,
    ColorVision.deuteranopia => LocaleKeys.visionDeuteranopia,
    ColorVision.tritanopia => LocaleKeys.visionTritanopia,
    ColorVision.achromatopsia => LocaleKeys.visionAchromatopsia,
    ColorVision.normal => LocaleKeys.toolsVision,
  };

  /// `#RRGGBB` before and after, isolated left-to-right.
  (String, String)? get probeHexes {
    final color = probe;
    if (color == null) return null;
    return (
      '\u2066${ColorFormatter.hex(color)}\u2069',
      '\u2066${ColorFormatter.hex(vision.simulate(color))}\u2069',
    );
  }

  String get hintKey => switch (tool) {
    ToolKind.gradient => switch (gradientStatus) {
      RequestStatus.loading => LocaleKeys.toolsWorking,
      RequestStatus.success when gradient!.isSolid =>
        LocaleKeys.toolsGradientSolid,
      _ => LocaleKeys.toolsGradientHint,
    },
    ToolKind.ruler => LocaleKeys.toolsRulerHint,
    ToolKind.grid => LocaleKeys.toolsGridSize,
    ToolKind.vision => LocaleKeys.toolsVisionHint,
  };

  /// The gradient to show and copy: found, and more than one color.
  DetectedGradient? get shownGradient {
    final found = gradient;
    if (gradientStatus != RequestStatus.success || found == null) return null;
    return found.isSolid ? null : found;
  }

  /// `W × H` of each measured element.
  List<String> get boxSizes => [
    for (final box in boxes)
      '\u2066${_number(toDp(box.right - box.left))} × '
          '${_number(toDp(box.bottom - box.top))} dp\u2069',
  ];

  /// Horizontal and vertical gap between the two elements, in dp.
  (String, String)? get gap {
    if (boxes.length < 2) return null;
    final (horizontal, vertical) = PixelRect.gap(boxes[0], boxes[1]);
    return (_dp(toDp(horizontal)), _dp(toDp(vertical)));
  }

  /// Length, across and down of the free ruler line, in dp.
  (String, String, String)? get line {
    if (tool != ToolKind.ruler || !hasLine) return null;
    final dx = (lineEnd!.$1 - lineStart!.$1).abs();
    final dy = (lineEnd!.$2 - lineStart!.$2).abs();
    final length = toDp(math.sqrt(dx * dx + dy * dy));
    return (_dp(length), _dp(toDp(dx)), _dp(toDp(dy)));
  }

  ToolsState copyWith({
    PixelPoint? lineStart,
    PixelPoint? lineEnd,
    DetectedGradient? gradient,
    RequestStatus? gradientStatus,
    List<PixelRect>? boxes,
    int? gridStep,
    double? gridOpacity,
    bool? copied,
    ColorVision? vision,
    ArgbColor? probe,
  }) {
    return ToolsState(
      frameWidth: frameWidth,
      frameHeight: frameHeight,
      densityDpi: densityDpi,
      tool: tool,
      lineStart: lineStart ?? this.lineStart,
      lineEnd: lineEnd ?? this.lineEnd,
      gradient: gradient ?? this.gradient,
      gradientStatus: gradientStatus ?? this.gradientStatus,
      boxes: boxes ?? this.boxes,
      gridStep: gridStep ?? this.gridStep,
      gridOpacity: gridOpacity ?? this.gridOpacity,
      copied: copied ?? this.copied,
      vision: vision ?? this.vision,
      probe: probe ?? this.probe,
    );
  }
}
