part of 'export_cubit.dart';

enum ExportStatus { loading, ready, missing }

enum ExportKind { text, image, ase }

/// A text format, the PNG image, or an Adobe `.ase` file.
class ExportTarget {
  const ExportTarget.text(ExportFormat this.format) : kind = ExportKind.text;

  const ExportTarget.image() : format = null, kind = ExportKind.image;

  const ExportTarget.ase() : format = null, kind = ExportKind.ase;

  final ExportFormat? format;
  final ExportKind kind;

  bool get isImage => kind == ExportKind.image;

  /// Text can be copied; the image and `.ase` are only shared.
  bool get isText => kind == ExportKind.text;

  static const List<ExportTarget> all = [
    ExportTarget.text(ExportFormat.flutter),
    ExportTarget.text(ExportFormat.css),
    ExportTarget.text(ExportFormat.json),
    ExportTarget.text(ExportFormat.tailwind),
    ExportTarget.text(ExportFormat.android),
    ExportTarget.text(ExportFormat.figma),
    ExportTarget.ase(),
    ExportTarget.image(),
  ];

  @override
  bool operator ==(Object other) =>
      other is ExportTarget && other.kind == kind && other.format == format;

  @override
  int get hashCode => Object.hash(kind, format);
}

enum ExportNotice { copied, failed }

class ExportState {
  final ExportStatus status;
  final ExportSource? source;
  final ExportTarget target;
  final ExportNotice? notice;
  final int noticeId;

  /// Export the suggested dark version (F35).
  final bool dark;

  const ExportState({
    this.status = ExportStatus.loading,
    this.source,
    this.target = const ExportTarget.text(ExportFormat.flutter),
    this.notice,
    this.noticeId = 0,
    this.dark = false,
  });

  bool get isSeed => source?.seed != null;

  /// A seed scheme's roles come from the algorithm; they stay put.
  bool get canEditRoles => source?.seed == null;

  /// A seed scheme has its own dark half already.
  bool get canMakeDark => source != null && source!.seed == null;

  /// What gets exported: the palette, or its dark version.
  ExportPalette? get palette {
    final source = this.source;
    if (source == null) return null;
    return dark && canMakeDark ? DarkMode.of(source.palette) : source.palette;
  }

  /// The file text, or null for the image and `.ase`.
  String? get text {
    final source = this.source;
    final palette = this.palette;
    final format = target.format;
    if (source == null || palette == null || format == null) return null;
    if (format == ExportFormat.flutter && source.seed != null) {
      return source.seed!.toFlutter();
    }
    return PaletteExporter.export(palette, format);
  }

  /// Three words for the mood of the palette (F38).
  List<String> get moodKeys {
    final source = this.source;
    if (source == null) return const [];
    final mood = PaletteMood.of([
      for (final entry in source.palette.entries) (entry.color, entry.share),
    ]);
    return [
      switch (mood.warmth) {
        MoodWarmth.warm => LocaleKeys.moodWarm,
        MoodWarmth.cool => LocaleKeys.moodCool,
        MoodWarmth.neutral => LocaleKeys.moodNeutral,
      },
      switch (mood.energy) {
        MoodEnergy.calm => LocaleKeys.moodCalm,
        MoodEnergy.vivid => LocaleKeys.moodVivid,
      },
      switch (mood.light) {
        MoodLight.light => LocaleKeys.moodLight,
        MoodLight.dark => LocaleKeys.moodDark,
        MoodLight.balanced => LocaleKeys.moodBalanced,
      },
    ];
  }

  /// Label of each color: its role or `extraN`, as the files name them.
  List<String> get names {
    final source = this.source;
    if (source == null) return const [];
    return [
      for (final (name, _) in PaletteExporter.named(source.palette)) name,
    ];
  }

  String? get noticeKey => switch (notice) {
    ExportNotice.copied => LocaleKeys.exportCopied,
    ExportNotice.failed => LocaleKeys.exportFailed,
    null => null,
  };

  ExportState copyWith({
    ExportStatus? status,
    ExportSource? source,
    ExportTarget? target,
    ExportNotice? notice,
    int? noticeId,
    bool? dark,
  }) {
    return ExportState(
      status: status ?? this.status,
      source: source ?? this.source,
      target: target ?? this.target,
      notice: notice ?? this.notice,
      noticeId: noticeId ?? this.noticeId,
      dark: dark ?? this.dark,
    );
  }
}
