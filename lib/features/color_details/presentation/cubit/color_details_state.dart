part of 'color_details_cubit.dart';

class ColorDetailsState {
  final ArgbColor color;
  final ColorDetails? details;
  final bool failed;
  final ColorFormat format;

  /// Saved colors to compare with (F19).
  final List<ArgbColor> choices;
  final ArgbColor? compare;
  final bool compareInvalid;
  final bool seedDark;

  /// Last copied text; [copyId] changes each copy.
  final String? copied;
  final int copyId;

  const ColorDetailsState({
    required this.color,
    this.details,
    this.failed = false,
    this.format = ColorFormat.hex,
    this.choices = const [],
    this.compare,
    this.compareInvalid = false,
    this.seedDark = false,
    this.copied,
    this.copyId = 0,
  });

  String get hex => ColorFormatter.hex(color);

  /// Every format, the user's own first.
  List<(String, String)> get formats => [
    for (final f in [format, ...ColorFormat.values.where((f) => f != format)])
      (f.label, ColorFormatter.format(color, f)),
  ];

  String valueOf(ArgbColor color) => ColorFormatter.format(color, format);

  String get hueKey => switch (details?.description.hue) {
    HueName.red || null => LocaleKeys.colorHueRed,
    HueName.orange => LocaleKeys.colorHueOrange,
    HueName.yellow => LocaleKeys.colorHueYellow,
    HueName.lime => LocaleKeys.colorHueLime,
    HueName.green => LocaleKeys.colorHueGreen,
    HueName.teal => LocaleKeys.colorHueTeal,
    HueName.cyan => LocaleKeys.colorHueCyan,
    HueName.blue => LocaleKeys.colorHueBlue,
    HueName.indigo => LocaleKeys.colorHueIndigo,
    HueName.purple => LocaleKeys.colorHuePurple,
    HueName.pink => LocaleKeys.colorHuePink,
    HueName.brown => LocaleKeys.colorHueBrown,
    HueName.gray => LocaleKeys.colorHueGray,
    HueName.black => LocaleKeys.colorHueBlack,
    HueName.white => LocaleKeys.colorHueWhite,
  };

  /// Null for a plain tone: the name is the hue alone.
  String? get toneKey => switch (details?.description.tone) {
    ToneName.light => LocaleKeys.colorToneLight,
    ToneName.dark => LocaleKeys.colorToneDark,
    ToneName.pale => LocaleKeys.colorTonePale,
    ToneName.deep => LocaleKeys.colorToneDeep,
    ToneName.plain || null => null,
  };

  double? get deltaE =>
      compare == null ? null : ColorDistance.ciede2000Between(color, compare!);

  /// "ΔE 3.42", floored like WebAIM's ratios so 2.299 never reads 2.30.
  String? get deltaLabel {
    final d = deltaE;
    return d == null ? null : ((d * 100).floor() / 100).toStringAsFixed(2);
  }

  String? get matchKey =>
      switch (deltaE == null ? null : ColorMatch.of(deltaE!)) {
        ColorMatch.same => LocaleKeys.detailsSame,
        ColorMatch.close => LocaleKeys.detailsClose,
        ColorMatch.different => LocaleKeys.detailsDifferent,
        null => null,
      };

  Map<String, ArgbColor> get seedRoles => seedDark
      ? details?.seed.dark ?? const {}
      : details?.seed.light ?? const {};

  ColorDetailsState copyWith({
    ColorDetails? details,
    bool? failed,
    ColorFormat? format,
    List<ArgbColor>? choices,
    ArgbColor? compare,
    bool clearCompare = false,
    bool? compareInvalid,
    bool? seedDark,
    String? copied,
    int? copyId,
  }) {
    return ColorDetailsState(
      color: color,
      details: details ?? this.details,
      failed: failed ?? this.failed,
      format: format ?? this.format,
      choices: choices ?? this.choices,
      compare: clearCompare ? null : compare ?? this.compare,
      compareInvalid: compareInvalid ?? this.compareInvalid,
      seedDark: seedDark ?? this.seedDark,
      copied: copied ?? this.copied,
      copyId: copyId ?? this.copyId,
    );
  }
}
