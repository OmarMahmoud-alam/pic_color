import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/pagination/pagination.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/features/library/data/models/requests/library_action_requests.dart';
import 'package:pic_color/features/library/domain/repositories/library_repository.dart';
import 'package:pic_color/features/library/presentation/cubit/library_cubit.dart';
import 'package:pic_color/translate/locale_keys.dart';

SavedColor saved(int id, {String? label, bool favorite = false}) => SavedColor(
  id: id,
  color: ArgbColor(0xFF000000 + id),
  createdAt: DateTime(2026, 12, 11),
  sourceLabel: label,
  isFavorite: favorite,
);

class FakeLibraryRepository implements LibraryRepository {
  final changes = StreamController<void>.broadcast();
  List<SavedColor> rows = [];
  final List<ColorsPageRequest> pages = [];
  final List<String> copied = [];
  DeletedColor? restored;
  bool failActions = false;

  @override
  Stream<void> get libraryChanges => changes.stream;

  @override
  Future<ApiResult<PagedResponse<SavedColor>>> colors(
    ColorsPageRequest request,
  ) async {
    pages.add(request);
    final items = rows
        .where((row) => !request.favoritesOnly || row.isFavorite)
        .toList();
    return ApiResult.success(
      PagedResponse(items: items, currentPage: 1, lastPage: 1),
    );
  }

  @override
  Future<ApiResult<List<HistoryEntry>>> history(HistoryRequest request) async =>
      ApiResult.success([
        HistoryEntry(
          id: 7,
          color: const ArgbColor(0xFF112233),
          createdAt: DateTime(2026),
        ),
      ]);

  @override
  Future<ApiResult<ColorFormat>> copyFormat(
    ReadColorFormatRequest request,
  ) async => const ApiResult.success(ColorFormat.rgb);

  @override
  Future<ApiResult<void>> setFavorite(SetFavoriteRequest request) async =>
      const ApiResult.success(null);

  @override
  Future<ApiResult<void>> updateNote(UpdateNoteRequest request) async =>
      const ApiResult.success(null);

  @override
  Future<ApiResult<DeletedColor?>> delete(DeleteColorRequest request) async {
    final row = rows.firstWhere((row) => row.id == request.id);
    rows = rows.where((row) => row.id != request.id).toList();
    return ApiResult.success(DeletedColor(row, null));
  }

  @override
  Future<ApiResult<void>> restore(RestoreColorRequest request) async {
    restored = request.deleted;
    rows = [...rows, request.deleted.color];
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<bool>> saveFromHistory(
    SaveHistoryEntryRequest request,
  ) async => const ApiResult.success(true);

  @override
  Future<ApiResult<void>> copy(CopyTextRequest request) async {
    if (failActions) return const ApiResult.failure(PlatformFailure());
    copied.add(request.text);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> share(ShareTextRequest request) async =>
      const ApiResult.success(null);

  List<SavedPalette> palettesRows = [
    SavedPalette(
      id: 4,
      createdAt: DateTime(2026),
      swatches: const [
        PaletteSwatch(color: ArgbColor(0xFF1DA1F2), share: 0.7),
        PaletteSwatch(color: ArgbColor(0xFF000000), share: 0.3),
      ],
    ),
  ];

  @override
  Future<ApiResult<List<SavedPalette>>> palettes(
    PalettesRequest request,
  ) async => ApiResult.success(palettesRows);

  final List<PinPaletteRequest> pins = [];

  @override
  Future<ApiResult<void>> pinPalette(PinPaletteRequest request) async {
    pins.add(request);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<SavedPalette?>> deletePalette(
    DeletePaletteRequest request,
  ) async {
    final palette = palettesRows.single;
    palettesRows = [];
    return ApiResult.success(palette);
  }

  @override
  Future<ApiResult<void>> restorePalette(RestorePaletteRequest request) async {
    palettesRows = [request.palette];
    return const ApiResult.success(null);
  }
}

void main() {
  late FakeLibraryRepository repository;

  setUp(
    () =>
        repository = FakeLibraryRepository()
          ..rows = [saved(1, label: 'A'), saved(2, label: 'B', favorite: true)],
  );

  test('load reads the format and the first page', () async {
    final cubit = LibraryCubit(repository);
    await cubit.load();
    expect(cubit.state.format, ColorFormat.rgb);
    expect(cubit.state.colors.items, hasLength(2));
    expect(cubit.state.startsGroup(1), isTrue);
    await cubit.close();
  });

  test('a page asked for before a reset is not appended twice', () async {
    final cubit = LibraryCubit(repository);
    final early = cubit.fetchNextPage();
    await cubit.load();
    await early;
    expect(cubit.state.colors.items, hasLength(2));
    await cubit.close();
  });

  test('favorites filter asks for favorites only, unstar removes it', () async {
    final cubit = LibraryCubit(repository);
    await cubit.load();
    await cubit.setFilter(LibraryFilter.favorites);
    expect(repository.pages.last.favoritesOnly, isTrue);
    expect(cubit.state.colors.items!.single.id, 2);
    await cubit.toggleFavorite(cubit.state.colors.items!.single);
    expect(cubit.state.colors.items, isEmpty);
    await cubit.close();
  });

  test('search sends the query and resets paging', () async {
    final cubit = LibraryCubit(repository);
    await cubit.load();
    await cubit.search('#1da');
    expect(repository.pages.last.query, '#1da');
    expect(repository.pages.last.page, 1);
    expect(cubit.state.emptyTitleKey, 'library.searchEmpty');
    await cubit.close();
  });

  test('delete offers undo, and undo restores the row', () async {
    final cubit = LibraryCubit(repository);
    await cubit.load();
    await cubit.delete(cubit.state.colors.items!.first);
    expect(cubit.state.colors.items, hasLength(1));
    expect(cubit.state.canUndo, isTrue);
    await cubit.undoDelete();
    expect(repository.restored!.color.id, 1);
    expect(cubit.state.colors.items, hasLength(2));
    expect(cubit.state.lastDeleted, isNull);
    await cubit.close();
  });

  test(
    'copy uses the saved format; a failure shows the failed notice',
    () async {
      final cubit = LibraryCubit(repository);
      await cubit.load();
      await cubit.copy(cubit.state.colors.items!.first);
      expect(repository.copied.single, startsWith('rgb('));
      expect(cubit.state.notice, LibraryNotice.copied);
      repository.failActions = true;
      await cubit.copy(cubit.state.colors.items!.first);
      expect(cubit.state.notice, LibraryNotice.failed);
      await cubit.close();
    },
  );

  test('history loads and one tap saves an entry once', () async {
    final cubit = LibraryCubit(repository);
    await cubit.setFilter(LibraryFilter.history);
    expect(cubit.state.history.single.id, 7);
    await cubit.saveFromHistory(cubit.state.history.single);
    expect(cubit.state.savedHistoryIds, {7});
    await cubit.close();
  });

  test('a save in the overlay reloads the list', () async {
    final cubit = LibraryCubit(repository);
    await cubit.load();
    repository.rows = [...repository.rows, saved(3)];
    repository.changes.add(null);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.colors.items, hasLength(3));
    await cubit.close();
  });

  test('palettes load, copy as one code per line, delete and undo', () async {
    final cubit = LibraryCubit(repository);
    await cubit.load();
    await cubit.setFilter(LibraryFilter.palettes);
    expect(cubit.state.palettes, hasLength(1));
    await cubit.copyPalette(cubit.state.palettes.single);
    expect(repository.copied.last, 'rgb(29, 161, 242)\nrgb(0, 0, 0)');
    // F29: pinning toggles from the palette's current state.
    await cubit.pinPalette(cubit.state.palettes.single);
    expect(repository.pins.single.pinned, isTrue);
    expect(cubit.state.noticeKey, LocaleKeys.libraryPinned);
    await cubit.deletePalette(cubit.state.palettes.single);
    expect(cubit.state.palettes, isEmpty);
    expect(cubit.state.canUndo, isTrue);
    await cubit.undoDelete();
    expect(cubit.state.palettes, hasLength(1));
    await cubit.close();
  });
}
