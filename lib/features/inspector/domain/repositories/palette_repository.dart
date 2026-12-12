import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/palette_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';

abstract class PaletteRepository {
  /// Palette size and copy format.
  Future<ApiResult<AppSettings>> settings(ReadSettingsRequest request);

  Future<ApiResult<List<PaletteSwatch>>> extract(ExtractPaletteRequest request);

  Future<ApiResult<void>> savePalette(SaveScreenPaletteRequest request);

  /// False when the same color from the same app was saved in the last 10 s.
  Future<ApiResult<bool>> saveSwatch(SaveSwatchRequest request);

  Future<ApiResult<void>> copy(CopyColorRequest request);
}
