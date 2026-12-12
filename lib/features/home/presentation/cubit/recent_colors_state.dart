part of 'recent_colors_cubit.dart';

class RecentColorsState {
  final List<SavedColor> colors;
  final RequestStatus status;
  final ColorFormat format;

  const RecentColorsState({
    this.colors = const [],
    this.status = RequestStatus.initial,
    this.format = ColorFormat.hex,
  });

  bool get isEmpty => status.isSuccess && colors.isEmpty;

  String valueOf(SavedColor color) =>
      ColorFormatter.format(color.color, format);

  RecentColorsState copyWith({
    List<SavedColor>? colors,
    RequestStatus? status,
    ColorFormat? format,
  }) {
    return RecentColorsState(
      colors: colors ?? this.colors,
      status: status ?? this.status,
      format: format ?? this.format,
    );
  }
}
