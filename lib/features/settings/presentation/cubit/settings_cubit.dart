import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/settings/data/models/requests/settings_screen_requests.dart';
import 'package:pic_color/features/settings/domain/repositories/settings_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'settings_state.dart';

/// The settings screen (F08). Every change is saved at once and reaches a
/// running overlay through `settingsChanged`.
class SettingsCubit extends SafeCubit<SettingsState> {
  SettingsCubit(this._repository) : super(const SettingsState());

  static final Logger _logger = Logger('SettingsCubit');

  final SettingsRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(languageCode: _repository.languageCode));
    final settings = await _repository.read(const ReadSettingsRequest());
    settings.fold(
      onSuccess: (settings) => emit(state.copyWith(settings: settings)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    await _checkVoice();
    final version = await _repository.version(const AppVersionRequest());
    version.fold(
      onSuccess: (version) => emit(state.copyWith(version: version)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
  }

  Future<void> setFormat(ColorFormat format) =>
      _save(state.settings.copyWith(format: format));

  Future<void> setBubbleSize(BubbleSize size) =>
      _save(state.settings.copyWith(bubbleSize: size));

  Future<void> setHaptics({required bool on}) =>
      _save(state.settings.copyWith(haptics: on));

  Future<void> setReopenLastMode({required bool on}) =>
      _save(state.settings.copyWith(reopenLastMode: on));

  Future<void> setShake({required bool on}) =>
      _save(state.settings.copyWith(shakeToCapture: on));

  Future<void> setSpeak({required bool on}) async {
    await _save(state.settings.copyWith(speakColor: on));
    await _checkVoice();
  }

  Future<void> openSpeechSettings() async {
    final result = await _repository.openSpeechSettings(
      const OpenSpeechSettingsRequest(),
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) => _logger.warning(failure.message),
    );
  }

  /// Back from the system settings: a voice may have been installed.
  Future<void> recheckVoice() => _checkVoice();

  Future<void> _checkVoice() async {
    if (!state.settings.speakColor) {
      emit(state.copyWith(voiceMissing: false));
      return;
    }
    final result = await _repository.hasSpeechVoice(
      SpeechVoiceRequest(state.languageCode),
    );
    result.fold(
      onSuccess: (has) => emit(state.copyWith(voiceMissing: !has)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
  }

  Future<void> setPaletteSize(int size) =>
      _save(state.settings.copyWith(paletteSize: size));

  Future<void> _save(AppSettings next) async {
    if (next == state.settings) return;
    final previous = state.settings;
    emit(state.copyWith(settings: next));
    final result = await _repository.save(SaveSettingsRequest(next));
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) {
        _logger.warning('Settings save failed: ${failure.message}');
        emit(
          state.copyWith(
            settings: previous,
            notice: SettingsNotice.saveFailed,
            noticeId: state.noticeId + 1,
          ),
        );
      },
    );
  }

  Future<void> setLanguage(String code) async {
    if (code == state.languageCode) return;
    final result = await _repository.setLanguage(SetLanguageRequest(code));
    result.fold(
      onSuccess: (_) => emit(state.copyWith(languageCode: code)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    await _checkVoice();
  }

  Future<void> clearHistory() async {
    final result = await _repository.clearHistory(const ClearHistoryRequest());
    result.fold(
      onSuccess: (_) => emit(
        state.copyWith(
          notice: SettingsNotice.historyCleared,
          noticeId: state.noticeId + 1,
        ),
      ),
      onFailure: (failure) => _logger.warning(failure.message),
    );
  }
}
