import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/pins_requests.dart';

/// Pins mode (F10): one pin on each main color.
abstract class PinsRepository {
  /// The pin count is the palette size; the labels use the copy format.
  Future<ApiResult<AppSettings>> settings(ReadSettingsRequest request);

  Future<ApiResult<List<ScreenPin>>> locate(LocatePinsRequest request);
}
