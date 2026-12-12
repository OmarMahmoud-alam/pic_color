import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_requests.dart';

/// The bubble's size (`settings.bubbleSize`) and the overlay's language,
/// both set in the app (F08).
abstract class BubbleAppearanceRepository {
  /// The app changed a setting (`settingsChanged`).
  Stream<void> get settingsChanges;

  /// Re-reads the settings written by the app and sizes the window to match.
  Future<ApiResult<BubbleSize>> apply(ReloadSettingsRequest request);
}
