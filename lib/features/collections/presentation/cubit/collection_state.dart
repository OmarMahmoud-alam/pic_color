part of 'collection_cubit.dart';

enum CollectionNotice { copied, failed }

class CollectionState {
  final int id;
  final RequestStatus status;
  final ColorCollection? collection;
  final List<SavedColor> colors;
  final ColorFormat format;

  /// The collection was deleted (here or elsewhere): leave the screen.
  final bool gone;
  final CollectionNotice? notice;
  final int noticeId;

  const CollectionState({
    required this.id,
    this.status = RequestStatus.loading,
    this.collection,
    this.colors = const [],
    this.format = ColorFormat.hex,
    this.gone = false,
    this.notice,
    this.noticeId = 0,
  });

  String get name => collection?.name ?? '';

  bool get isEmpty => status == RequestStatus.success && colors.isEmpty;

  String valueOf(SavedColor color) =>
      ColorFormatter.format(color.color, format);

  String? get noticeKey => switch (notice) {
    CollectionNotice.copied => LocaleKeys.libraryCopied,
    CollectionNotice.failed => LocaleKeys.collectionsFailed,
    null => null,
  };

  CollectionState copyWith({
    RequestStatus? status,
    ColorCollection? collection,
    List<SavedColor>? colors,
    ColorFormat? format,
    bool? gone,
    CollectionNotice? notice,
    int? noticeId,
  }) {
    return CollectionState(
      id: id,
      status: status ?? this.status,
      collection: collection ?? this.collection,
      colors: colors ?? this.colors,
      format: format ?? this.format,
      gone: gone ?? this.gone,
      notice: notice ?? this.notice,
      noticeId: noticeId ?? this.noticeId,
    );
  }
}
