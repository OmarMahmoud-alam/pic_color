import 'dart:async';

import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/pagination/pagination.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/features/library/data/models/requests/library_action_requests.dart';
import 'package:pic_color/features/library/domain/repositories/library_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'library_state.dart';

/// The library screen (F05) and its history list (F09).
class LibraryCubit extends SafeCubit<LibraryState> {
  LibraryCubit(this._repository)
    : super(LibraryState(colors: AppPagingState<SavedColor>())) {
    _changes = _repository.libraryChanges.listen((_) => unawaited(_onChange()));
  }

  static final Logger _logger = Logger('LibraryCubit');

  final LibraryRepository _repository;
  late final StreamSubscription<void> _changes;

  /// Bumped on every reset, so a page asked for before it is dropped
  /// instead of appended twice.
  int _generation = 0;

  Future<void> load() async {
    final format = await _repository.copyFormat(const ReadColorFormatRequest());
    format.fold(
      onSuccess: (format) => emit(state.copyWith(format: format)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    await refresh();
  }

  Future<void> fetchNextPage() async {
    final paging = state.colors;
    if (paging.isLoading || !paging.hasNextPage) return;
    final generation = _generation;
    emit(state.copyWith(colors: paging.loading()));
    final result = await _repository.colors(
      ColorsPageRequest(
        page: paging.nextIntPageKey,
        query: state.query,
        favoritesOnly: state.filter == LibraryFilter.favorites,
        grouping: state.grouping,
      ),
    );
    if (generation != _generation) return;
    result.fold(
      onSuccess: (page) =>
          emit(state.copyWith(colors: state.colors.appendPage(page))),
      onFailure: (failure) =>
          emit(state.copyWith(colors: state.colors.failed(failure.message))),
    );
  }

  Future<void> refresh() {
    _generation++;
    emit(state.copyWith(colors: state.colors.reset()));
    return fetchNextPage();
  }

  /// Something changed on disk (the overlay saved): reload what is shown.
  Future<void> reload() async {
    await refresh();
    if (state.filter == LibraryFilter.history) await loadHistory();
    if (state.filter == LibraryFilter.palettes) await loadPalettes();
  }

  /// The overlay saved something or the copy format changed.
  Future<void> _onChange() async {
    final format = await _repository.copyFormat(const ReadColorFormatRequest());
    format.fold(
      onSuccess: (format) => emit(state.copyWith(format: format)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    await reload();
  }

  Future<void> setFilter(LibraryFilter filter) async {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter));
    if (state.showsColors) return refresh();
    if (filter == LibraryFilter.history) return loadHistory();
    if (filter == LibraryFilter.palettes) return loadPalettes();
  }

  Future<void> search(String query) async {
    if (query == state.query) return;
    emit(state.copyWith(query: query));
    await refresh();
  }

  Future<void> toggleGrouping() async {
    emit(
      state.copyWith(
        grouping: state.grouping == LibraryGrouping.app
            ? LibraryGrouping.date
            : LibraryGrouping.app,
      ),
    );
    await refresh();
  }

  Future<void> toggleFavorite(SavedColor color) async {
    final next = !color.isFavorite;
    final result = await _repository.setFavorite(
      SetFavoriteRequest(id: color.id, isFavorite: next),
    );
    result.fold(
      onSuccess: (_) {
        if (state.filter == LibraryFilter.favorites && !next) {
          emit(
            state.copyWith(
              colors: state.colors.removeWhere((item) => item.id == color.id),
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            colors: state.colors.updateWhere(
              (item) => item.id == color.id,
              (item) => item.copyWith(isFavorite: next),
            ),
          ),
        );
      },
      onFailure: _failed,
    );
  }

  Future<void> updateNote(SavedColor color, String note) async {
    final result = await _repository.updateNote(
      UpdateNoteRequest(id: color.id, note: note),
    );
    result.fold(
      onSuccess: (_) => emit(
        state.copyWith(
          colors: state.colors.updateWhere(
            (item) => item.id == color.id,
            (item) => item.copyWith(note: note.trim()),
          ),
        ),
      ),
      onFailure: _failed,
    );
  }

  Future<void> delete(SavedColor color) async {
    final result = await _repository.delete(DeleteColorRequest(color.id));
    result.fold(
      onSuccess: (deleted) => emit(
        state.copyWith(
          colors: state.colors.removeWhere((item) => item.id == color.id),
          lastDeleted: deleted,
          notice: LibraryNotice.deleted,
          noticeId: state.noticeId + 1,
        ),
      ),
      onFailure: _failed,
    );
  }

  Future<void> undoDelete() async {
    final palette = state.lastDeletedPalette;
    if (state.notice == LibraryNotice.paletteDeleted && palette != null) {
      emit(state.copyWith(clearDeletedPalette: true));
      final restored = await _repository.restorePalette(
        RestorePaletteRequest(palette),
      );
      return restored.fold<Future<void>>(
        onSuccess: (_) => loadPalettes(),
        onFailure: (failure) async => _failed(failure),
      );
    }
    final deleted = state.lastDeleted;
    if (deleted == null) return;
    emit(state.copyWith(clearDeleted: true));
    final result = await _repository.restore(RestoreColorRequest(deleted));
    await result.fold<Future<void>>(
      onSuccess: (_) => refresh(),
      onFailure: (failure) async => _failed(failure),
    );
  }

  Future<void> copy(SavedColor color) async {
    final result = await _repository.copy(
      CopyTextRequest(state.valueOf(color)),
    );
    result.fold(
      onSuccess: (_) => _notify(LibraryNotice.copied),
      onFailure: _failed,
    );
  }

  Future<void> share(SavedColor color) async {
    final result = await _repository.share(
      ShareTextRequest(state.valueOf(color)),
    );
    result.fold(onSuccess: (_) {}, onFailure: _failed);
  }

  Future<void> loadHistory() async {
    emit(state.copyWith(historyStatus: RequestStatus.loading));
    final result = await _repository.history(const HistoryRequest());
    result.fold(
      onSuccess: (entries) => emit(
        state.copyWith(history: entries, historyStatus: RequestStatus.success),
      ),
      onFailure: (failure) {
        _logger.warning(failure.message);
        emit(state.copyWith(historyStatus: RequestStatus.failure));
      },
    );
  }

  /// One tap moves a history entry into the saved colors (F09).
  Future<void> saveFromHistory(HistoryEntry entry) async {
    if (state.savedHistoryIds.contains(entry.id)) return;
    final result = await _repository.saveFromHistory(
      SaveHistoryEntryRequest(entry),
    );
    result.fold(
      onSuccess: (_) => emit(
        state.copyWith(
          savedHistoryIds: {...state.savedHistoryIds, entry.id},
          notice: LibraryNotice.savedFromHistory,
          noticeId: state.noticeId + 1,
        ),
      ),
      onFailure: _failed,
    );
  }

  Future<void> loadPalettes() async {
    emit(state.copyWith(palettesStatus: RequestStatus.loading));
    final result = await _repository.palettes(const PalettesRequest());
    result.fold(
      onSuccess: (palettes) => emit(
        state.copyWith(
          palettes: palettes,
          palettesStatus: RequestStatus.success,
        ),
      ),
      onFailure: (failure) {
        _logger.warning(failure.message);
        emit(state.copyWith(palettesStatus: RequestStatus.failure));
      },
    );
  }

  Future<void> deletePalette(SavedPalette palette) async {
    final result = await _repository.deletePalette(
      DeletePaletteRequest(palette.id),
    );
    result.fold(
      onSuccess: (deleted) => emit(
        state.copyWith(
          palettes: [
            for (final item in state.palettes)
              if (item.id != palette.id) item,
          ],
          lastDeletedPalette: deleted,
          notice: LibraryNotice.paletteDeleted,
          noticeId: state.noticeId + 1,
        ),
      ),
      onFailure: _failed,
    );
  }

  /// F29: the widget shows this palette (the change stream reloads the
  /// list with the new pin).
  Future<void> pinPalette(SavedPalette palette) async {
    final pinned = !palette.isFavorite;
    final result = await _repository.pinPalette(
      PinPaletteRequest(id: palette.id, pinned: pinned),
    );
    result.fold(
      onSuccess: (_) {
        if (pinned) _notify(LibraryNotice.palettePinned);
      },
      onFailure: _failed,
    );
  }

  Future<void> sharePalette(SavedPalette palette) async {
    final result = await _repository.share(
      ShareTextRequest(state.valueOfPalette(palette)),
    );
    result.fold(onSuccess: (_) {}, onFailure: _failed);
  }

  Future<void> copyPalette(SavedPalette palette) async {
    final result = await _repository.copy(
      CopyTextRequest(state.valueOfPalette(palette)),
    );
    result.fold(
      onSuccess: (_) => _notify(LibraryNotice.copied),
      onFailure: _failed,
    );
  }

  void _notify(LibraryNotice notice) =>
      emit(state.copyWith(notice: notice, noticeId: state.noticeId + 1));

  void _failed(Object failure) {
    _logger.warning('Library action failed: $failure');
    _notify(LibraryNotice.failed);
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
