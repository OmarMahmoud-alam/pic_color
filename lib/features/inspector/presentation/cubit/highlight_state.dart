part of 'highlight_cubit.dart';

class HighlightState {
  static const double minThreshold = 1;
  static const double maxThreshold = 30;
  static const double defaultThreshold = 6;

  /// The highlighted color; null when nothing is highlighted.
  final ArgbColor? target;

  /// ΔE: pixels this close to [target] stay lit.
  final double threshold;
  final RequestStatus status;
  final MaskField? field;

  /// The dimming layer, shrunk; drawn stretched over the frame.
  final ui.Image? image;

  /// The fraction of the screen left lit, 0–1.
  final double litShare;

  const HighlightState({
    this.target,
    this.threshold = defaultThreshold,
    this.status = RequestStatus.initial,
    this.field,
    this.image,
    this.litShare = 0,
  });

  bool get isActive => target != null;

  /// "12%"; "<1%" when some but very little is lit.
  String get litLabel {
    final percent = (litShare * 100).round();
    if (percent == 0 && litShare > 0) return '<1%';
    return '$percent%';
  }

  String get hex =>
      target == null ? '' : ColorFormatter.format(target!, ColorFormat.hex);

  HighlightState copyWith({
    double? threshold,
    RequestStatus? status,
    MaskField? field,
    ui.Image? image,
    double? litShare,
  }) {
    return HighlightState(
      target: target,
      threshold: threshold ?? this.threshold,
      status: status ?? this.status,
      field: field ?? this.field,
      image: image ?? this.image,
      litShare: litShare ?? this.litShare,
    );
  }
}
