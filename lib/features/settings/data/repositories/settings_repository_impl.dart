import 'dart:ui';

import 'package:package_info_plus/package_info_plus.dart';

import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_local_data_source.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/settings/data/models/requests/settings_screen_requests.dart';
import 'package:pic_color/features/settings/domain/repositories/settings_repository.dart';
import 'package:pic_color/translate/app_locale.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(
    this._settings,
    this._bridge,
    this._locale,
    this._library,
  );

  final SettingsLocalDataSource _settings;
  final OverlayBridge _bridge;
  final AppLocaleController _locale;
  final ColorLibraryDataSource _library;

  @override
  Future<ApiResult<AppSettings>> read(ReadSettingsRequest request) =>
      ErrorHandler.guard(() async => _settings.read(request));

  @override
  Future<ApiResult<void>> save(SaveSettingsRequest request) =>
      ErrorHandler.guard(() async {
        await _settings.write(request);
        await _bridge.notifySettingsChanged();
      });

  @override
  String get languageCode => _locale.locale.languageCode;

  @override
  Future<ApiResult<void>> setLanguage(SetLanguageRequest request) =>
      ErrorHandler.guard(() async {
        await _locale.setLocale(Locale(request.languageCode));
        await _bridge.notifySettingsChanged();
      });

  @override
  Future<ApiResult<bool>> hasSpeechVoice(SpeechVoiceRequest request) =>
      ErrorHandler.guard(() => _bridge.hasSpeechVoice(request.languageCode));

  @override
  Future<ApiResult<void>> openSpeechSettings(
    OpenSpeechSettingsRequest request,
  ) => ErrorHandler.guard(_bridge.openSpeechSettings);

  @override
  Future<ApiResult<String>> version(AppVersionRequest request) =>
      ErrorHandler.guard(() async {
        final info = await PackageInfo.fromPlatform();
        return info.version;
      });

  @override
  Future<ApiResult<void>> clearHistory(ClearHistoryRequest request) =>
      ErrorHandler.guard(() => _library.clearHistory(request));
}
