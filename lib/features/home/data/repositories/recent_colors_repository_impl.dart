import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/settings/settings_local_data_source.dart';
import 'package:pic_color/core/utils/merge_streams.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/home/domain/repositories/recent_colors_repository.dart';

class RecentColorsRepositoryImpl implements RecentColorsRepository {
  RecentColorsRepositoryImpl(this._library, this._formats, this._bridge);

  final ColorLibraryDataSource _library;
  final SettingsLocalDataSource _formats;
  final OverlayBridge _bridge;

  @override
  Stream<void> get libraryChanges => mergeStreams([
    _bridge.libraryChanges,
    _library.changes,
    _formats.changes,
  ]);

  @override
  Future<ApiResult<List<SavedColor>>> recent(RecentColorsRequest request) =>
      ErrorHandler.guard(() => _library.recent(request));

  @override
  Future<ApiResult<ColorFormat>> format(ReadColorFormatRequest request) =>
      ErrorHandler.guard(
        () async => _formats.read(const ReadSettingsRequest()).format,
      );

  @override
  Future<ApiResult<void>> setFavorite(SetFavoriteRequest request) =>
      ErrorHandler.guard(() => _library.setFavorite(request));
}
