part of 'library_cubit.dart';

/// The chips at the top of the library (FigCraft 03).
enum LibraryFilter { all, favorites, palettes, history }

/// A one-off message for the listener section; [LibraryState.noticeId]
/// changes each time so the same notice can show twice.
enum LibraryNotice {
  copied,
  deleted,
  paletteDeleted,
  palettePinned,
  savedFromHistory,
  failed,
}

class LibraryState {
  final LibraryFilter filter;
  final String query;
  final LibraryGrouping grouping;
  final AppPagingState<SavedColor> colors;
  final List<HistoryEntry> history;
  final RequestStatus historyStatus;

  /// Ids saved from the history in this visit; their button shows done.
  final Set<int> savedHistoryIds;
  final List<SavedPalette> palettes;
  final RequestStatus palettesStatus;
  final ColorFormat format;

  final LibraryNotice? notice;
  final int noticeId;

  /// The last deleted color, while "Undo" can still bring it back.
  final DeletedColor? lastDeleted;

  /// The last deleted palette, while "Undo" can bring it back.
  final SavedPalette? lastDeletedPalette;

  LibraryState({
    this.filter = LibraryFilter.all,
    this.query = '',
    this.grouping = LibraryGrouping.app,
    required this.colors,
    this.history = const [],
    this.historyStatus = RequestStatus.initial,
    this.savedHistoryIds = const {},
    this.palettes = const [],
    this.palettesStatus = RequestStatus.initial,
    this.format = ColorFormat.hex,
    this.notice,
    this.noticeId = 0,
    this.lastDeleted,
    this.lastDeletedPalette,
  });

  bool get showsColors =>
      filter == LibraryFilter.all || filter == LibraryFilter.favorites;

  /// The text a color is copied and shared as.
  String valueOf(SavedColor color) =>
      ColorFormatter.format(color.color, format);

  /// The heading a color sits under: its app, or its day.
  String? groupKeyOf(SavedColor color) => switch (grouping) {
    LibraryGrouping.app => color.sourceLabel ?? color.sourcePackage,
    LibraryGrouping.date =>
      '${color.createdAt.year}-${color.createdAt.month}-${color.createdAt.day}',
  };

  /// True when [index] starts a new group, so a heading goes above it.
  bool startsGroup(int index) {
    final items = colors.items ?? const [];
    if (index <= 0 || index >= items.length) return index == 0;
    return groupKeyOf(items[index]) != groupKeyOf(items[index - 1]);
  }

  bool get isSearching => query.trim().isNotEmpty;

  /// The empty colors list: no match, no favorites, or nothing saved yet.
  String get emptyTitleKey => isSearching
      ? LocaleKeys.librarySearchEmpty
      : filter == LibraryFilter.favorites
      ? LocaleKeys.libraryFavoritesEmpty
      : LocaleKeys.libraryEmptyTitle;

  /// How to save a first color; only when the library is really empty.
  String? get emptyMessageKey => isSearching || filter != LibraryFilter.all
      ? null
      : LocaleKeys.libraryEmptyMessage;

  /// The text shown for the last [notice].
  String? get noticeKey => switch (notice) {
    LibraryNotice.copied => LocaleKeys.libraryCopied,
    LibraryNotice.deleted => LocaleKeys.libraryDeleted,
    LibraryNotice.paletteDeleted => LocaleKeys.libraryPaletteDeleted,
    LibraryNotice.palettePinned => LocaleKeys.libraryPinned,
    LibraryNotice.savedFromHistory => LocaleKeys.librarySavedFromHistory,
    LibraryNotice.failed => LocaleKeys.libraryActionFailed,
    null => null,
  };

  /// Only a delete offers "Undo".
  bool get canUndo =>
      (notice == LibraryNotice.deleted && lastDeleted != null) ||
      (notice == LibraryNotice.paletteDeleted && lastDeletedPalette != null);

  /// What sharing or copying a palette sends: one code per line.
  String valueOfPalette(SavedPalette palette) => [
    for (final swatch in palette.swatches)
      ColorFormatter.format(swatch.color, format),
  ].join('\n');

  LibraryState copyWith({
    LibraryFilter? filter,
    String? query,
    LibraryGrouping? grouping,
    AppPagingState<SavedColor>? colors,
    List<HistoryEntry>? history,
    RequestStatus? historyStatus,
    Set<int>? savedHistoryIds,
    List<SavedPalette>? palettes,
    RequestStatus? palettesStatus,
    ColorFormat? format,
    LibraryNotice? notice,
    int? noticeId,
    DeletedColor? lastDeleted,
    bool clearDeleted = false,
    SavedPalette? lastDeletedPalette,
    bool clearDeletedPalette = false,
  }) {
    return LibraryState(
      filter: filter ?? this.filter,
      query: query ?? this.query,
      grouping: grouping ?? this.grouping,
      colors: colors ?? this.colors,
      history: history ?? this.history,
      historyStatus: historyStatus ?? this.historyStatus,
      savedHistoryIds: savedHistoryIds ?? this.savedHistoryIds,
      palettes: palettes ?? this.palettes,
      palettesStatus: palettesStatus ?? this.palettesStatus,
      format: format ?? this.format,
      notice: notice ?? this.notice,
      noticeId: noticeId ?? this.noticeId,
      lastDeleted: clearDeleted ? null : lastDeleted ?? this.lastDeleted,
      lastDeletedPalette: clearDeletedPalette
          ? null
          : lastDeletedPalette ?? this.lastDeletedPalette,
    );
  }
}
