part of 'palette_cubit.dart';

class PaletteState {
  final RequestStatus status;
  final List<PaletteSwatch> swatches;
  final ColorFormat format;
  final RequestStatus saveStatus;

  /// Swatch indexes saved one by one in this session.
  final Set<int> savedSwatches;

  /// The swatch whose code was copied last; cleared by the next copy.
  final int? copiedIndex;

  /// Every distinct color (default), or only the [topCount] main ones.
  final bool showAll;
  final int topCount;

  const PaletteState({
    this.showAll = true,
    this.topCount = 8,
    this.status = RequestStatus.initial,
    this.swatches = const [],
    this.format = ColorFormat.hex,
    this.saveStatus = RequestStatus.initial,
    this.savedSwatches = const {},
    this.copiedIndex,
  });

  String valueOf(PaletteSwatch swatch) =>
      ColorFormatter.format(swatch.color, format);

  /// "37%"; at least 1% so a thin color never reads as nothing.
  String percentOf(PaletteSwatch swatch) =>
      '${(swatch.share * 100).round().clamp(1, 100)}%';

  bool get isSaved => saveStatus.isSuccess;

  bool get canSave =>
      status.isSuccess && swatches.isNotEmpty && saveStatus.isInitial;

  PaletteState copyWith({
    RequestStatus? status,
    List<PaletteSwatch>? swatches,
    ColorFormat? format,
    RequestStatus? saveStatus,
    Set<int>? savedSwatches,
    int? copiedIndex,
    bool? showAll,
    int? topCount,
  }) {
    return PaletteState(
      showAll: showAll ?? this.showAll,
      topCount: topCount ?? this.topCount,
      status: status ?? this.status,
      swatches: swatches ?? this.swatches,
      format: format ?? this.format,
      saveStatus: saveStatus ?? this.saveStatus,
      savedSwatches: savedSwatches ?? this.savedSwatches,
      copiedIndex: copiedIndex ?? this.copiedIndex,
    );
  }
}
