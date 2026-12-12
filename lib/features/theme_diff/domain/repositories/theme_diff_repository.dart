import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/theme_diff/data/models/requests/theme_diff_requests.dart';
import 'package:pic_color/features/theme_diff/domain/entities/theme_diff_source.dart';

abstract class ThemeDiffRepository {
  /// Null when the palette was deleted meanwhile.
  Future<ApiResult<ThemeDiffSource?>> load(LoadThemeDiffRequest request);
}
