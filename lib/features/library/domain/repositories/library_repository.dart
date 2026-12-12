import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/pagination/pagination.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/features/library/data/models/requests/library_action_requests.dart';

abstract class LibraryRepository {
  /// The overlay saved something, or the copy format changed.
  Stream<void> get libraryChanges;

  Future<ApiResult<PagedResponse<SavedColor>>> colors(
    ColorsPageRequest request,
  );

  Future<ApiResult<List<HistoryEntry>>> history(HistoryRequest request);

  /// The format colors are copied and shared in (`settings.colorFormat`).
  Future<ApiResult<ColorFormat>> copyFormat(ReadColorFormatRequest request);

  Future<ApiResult<void>> setFavorite(SetFavoriteRequest request);

  Future<ApiResult<void>> updateNote(UpdateNoteRequest request);

  Future<ApiResult<DeletedColor?>> delete(DeleteColorRequest request);

  Future<ApiResult<void>> restore(RestoreColorRequest request);

  /// False when it was already saved in the last 10 s.
  Future<ApiResult<bool>> saveFromHistory(SaveHistoryEntryRequest request);

  Future<ApiResult<void>> copy(CopyTextRequest request);

  Future<ApiResult<void>> share(ShareTextRequest request);

  Future<ApiResult<List<SavedPalette>>> palettes(PalettesRequest request);

  Future<ApiResult<SavedPalette?>> deletePalette(DeletePaletteRequest request);

  Future<ApiResult<void>> pinPalette(PinPaletteRequest request);

  Future<ApiResult<void>> restorePalette(RestorePaletteRequest request);
}
