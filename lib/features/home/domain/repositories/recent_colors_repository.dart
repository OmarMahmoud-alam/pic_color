import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';

/// Home's "آخر الألوان" (FigCraft 02).
abstract class RecentColorsRepository {
  /// The overlay saved a color, or the library tab changed one.
  Stream<void> get libraryChanges;

  Future<ApiResult<List<SavedColor>>> recent(RecentColorsRequest request);

  Future<ApiResult<ColorFormat>> format(ReadColorFormatRequest request);

  Future<ApiResult<void>> setFavorite(SetFavoriteRequest request);
}
