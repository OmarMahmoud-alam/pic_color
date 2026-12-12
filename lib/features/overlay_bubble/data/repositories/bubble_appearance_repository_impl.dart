import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/platform/overlay_window.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_local_data_source.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/overlay_bubble/domain/repositories/bubble_appearance_repository.dart';
import 'package:pic_color/translate/app_locale.dart';

class BubbleAppearanceRepositoryImpl implements BubbleAppearanceRepository {
  BubbleAppearanceRepositoryImpl(
    this._settings,
    this._window,
    this._bridge,
    this._locale,
  );

  final SettingsLocalDataSource _settings;
  final OverlayWindow _window;
  final OverlayBridge _bridge;
  final AppLocaleController _locale;

  @override
  Stream<void> get settingsChanges => _bridge.settingsChanges;

  @override
  Future<ApiResult<BubbleSize>> apply(ReloadSettingsRequest request) =>
      ErrorHandler.guard(() async {
        await _settings.reload(request);
        await _locale.reload();
        final settings = _settings.read(const ReadSettingsRequest());
        await _window.setBubbleSize(settings.bubbleSize.dp);
        await _window.setShakeEnabled(enabled: settings.shakeToCapture);
        await _window.setSpeechEnabled(enabled: settings.speakColor);
        return settings.bubbleSize;
      });
}
