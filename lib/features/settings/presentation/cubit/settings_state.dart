part of 'settings_cubit.dart';

/// A one-off message; [SettingsState.noticeId] changes each time.
enum SettingsNotice { historyCleared, saveFailed }

class SettingsState {
  final AppSettings settings;
  final String languageCode;
  final String? version;
  final SettingsNotice? notice;
  final int noticeId;

  /// F24: speech is on but the device has no offline voice for the
  /// app's language, so nothing would be said.
  final bool voiceMissing;

  const SettingsState({
    this.settings = const AppSettings(),
    this.languageCode = 'ar',
    this.version,
    this.notice,
    this.noticeId = 0,
    this.voiceMissing = false,
  });

  String? get noticeKey => switch (notice) {
    SettingsNotice.historyCleared => LocaleKeys.settingsHistoryCleared,
    SettingsNotice.saveFailed => LocaleKeys.settingsSaveFailed,
    null => null,
  };

  SettingsState copyWith({
    AppSettings? settings,
    String? languageCode,
    String? version,
    SettingsNotice? notice,
    int? noticeId,
    bool? voiceMissing,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      languageCode: languageCode ?? this.languageCode,
      version: version ?? this.version,
      notice: notice ?? this.notice,
      noticeId: noticeId ?? this.noticeId,
      voiceMissing: voiceMissing ?? this.voiceMissing,
    );
  }
}
