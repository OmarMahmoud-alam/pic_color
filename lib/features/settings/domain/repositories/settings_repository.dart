import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/settings/data/models/requests/settings_screen_requests.dart';

abstract class SettingsRepository {
  Future<ApiResult<AppSettings>> read(ReadSettingsRequest request);

  /// Saves and tells a running overlay (`settingsChanged`).
  Future<ApiResult<void>> save(SaveSettingsRequest request);

  String get languageCode;

  Future<ApiResult<void>> setLanguage(SetLanguageRequest request);

  Future<ApiResult<String>> version(AppVersionRequest request);

  Future<ApiResult<void>> clearHistory(ClearHistoryRequest request);

  Future<ApiResult<bool>> hasSpeechVoice(SpeechVoiceRequest request);

  Future<ApiResult<void>> openSpeechSettings(OpenSpeechSettingsRequest request);
}
