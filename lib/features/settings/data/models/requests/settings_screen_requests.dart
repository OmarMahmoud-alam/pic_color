/// Switches the app language; [languageCode] is `ar` or `en`.
class SetLanguageRequest {
  const SetLanguageRequest(this.languageCode);

  final String languageCode;
}

/// The installed version for "عن التطبيق".
class AppVersionRequest {
  const AppVersionRequest();
}

/// F24: is there an offline voice for [languageCode]?
class SpeechVoiceRequest {
  const SpeechVoiceRequest(this.languageCode);

  final String languageCode;
}

/// Opens the system text-to-speech settings.
class OpenSpeechSettingsRequest {
  const OpenSpeechSettingsRequest();
}
