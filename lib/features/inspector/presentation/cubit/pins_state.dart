part of 'pins_cubit.dart';

class PinsState {
  final RequestStatus status;
  final List<ScreenPin> pins;
  final ColorFormat format;

  /// How many main colors get a pin (the palette size setting).
  final int count;

  /// The pin whose code was copied last.
  final int? copiedIndex;

  const PinsState({
    this.status = RequestStatus.initial,
    this.pins = const [],
    this.format = ColorFormat.hex,
    this.count = 8,
    this.copiedIndex,
  });

  String valueOf(ScreenPin pin) => ColorFormatter.format(pin.color, format);

  /// The marker's ring: black or white, whichever stands out on the pin.
  ArgbColor ringOf(ScreenPin pin) => Contrast.bestTextOn(pin.color);

  bool get isEmpty => status.isSuccess && pins.isEmpty;

  /// The footer's line for each stage.
  String get messageKey {
    if (status.isFailure) return LocaleKeys.pinsFailed;
    if (isEmpty) return LocaleKeys.pinsEmpty;
    if (status.isSuccess) return LocaleKeys.pinsHint;
    return LocaleKeys.pinsLoading;
  }

  PinsState copyWith({
    RequestStatus? status,
    List<ScreenPin>? pins,
    ColorFormat? format,
    int? count,
    int? copiedIndex,
  }) {
    return PinsState(
      status: status ?? this.status,
      pins: pins ?? this.pins,
      format: format ?? this.format,
      count: count ?? this.count,
      copiedIndex: copiedIndex ?? this.copiedIndex,
    );
  }
}
