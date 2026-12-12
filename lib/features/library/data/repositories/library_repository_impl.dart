import 'package:flutter/services.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/pagination/pagination.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/settings/settings_local_data_source.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/core/utils/merge_streams.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/features/library/data/models/requests/library_action_requests.dart';
import 'package:pic_color/features/library/domain/repositories/library_repository.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  LibraryRepositoryImpl(this._library, this._formats, this._bridge);

  final ColorLibraryDataSource _library;
  final SettingsLocalDataSource _formats;
  final OverlayBridge _bridge;

  @override
  Stream<void> get libraryChanges =>
      mergeStreams([_bridge.libraryChanges, _formats.changes]);

  @override
  Future<ApiResult<PagedResponse<SavedColor>>> colors(
    ColorsPageRequest request,
  ) => ErrorHandler.guard(() async {
    final items = await _library.colors(request);
    final full = items.length == request.pageSize;
    return PagedResponse(
      items: items,
      currentPage: request.page,
      lastPage: full ? request.page + 1 : request.page,
    );
  });

  @override
  Future<ApiResult<List<HistoryEntry>>> history(HistoryRequest request) =>
      ErrorHandler.guard(() => _library.history(request));

  @override
  Future<ApiResult<ColorFormat>> copyFormat(ReadColorFormatRequest request) =>
      ErrorHandler.guard(
        () async => _formats.read(const ReadSettingsRequest()).format,
      );

  @override
  Future<ApiResult<void>> setFavorite(SetFavoriteRequest request) =>
      ErrorHandler.guard(() => _library.setFavorite(request));

  @override
  Future<ApiResult<void>> updateNote(UpdateNoteRequest request) =>
      ErrorHandler.guard(() => _library.updateNote(request));

  @override
  Future<ApiResult<DeletedColor?>> delete(DeleteColorRequest request) =>
      ErrorHandler.guard(() => _library.delete(request));

  @override
  Future<ApiResult<void>> restore(RestoreColorRequest request) =>
      ErrorHandler.guard(() => _library.restore(request.deleted));

  @override
  Future<ApiResult<bool>> saveFromHistory(SaveHistoryEntryRequest request) =>
      ErrorHandler.guard(() async {
        final saved = await _library.saveColor(
          SaveColorRequest(
            color: request.entry.color,
            sourcePackage: request.entry.sourcePackage,
          ),
        );
        return saved != null;
      });

  @override
  Future<ApiResult<void>> copy(CopyTextRequest request) => ErrorHandler.guard(
    () => Clipboard.setData(ClipboardData(text: request.text)),
  );

  @override
  Future<ApiResult<void>> share(ShareTextRequest request) =>
      ErrorHandler.guard(() => _bridge.shareText(request.text));

  @override
  Future<ApiResult<List<SavedPalette>>> palettes(PalettesRequest request) =>
      ErrorHandler.guard(() => _library.palettes(request));

  @override
  Future<ApiResult<SavedPalette?>> deletePalette(
    DeletePaletteRequest request,
  ) => ErrorHandler.guard(() => _library.deletePalette(request));

  @override
  Future<ApiResult<void>> pinPalette(PinPaletteRequest request) =>
      ErrorHandler.guard(() => _library.pinPalette(request));

  @override
  Future<ApiResult<void>> restorePalette(RestorePaletteRequest request) =>
      ErrorHandler.guard(() => _library.restorePalette(request.palette));
}
