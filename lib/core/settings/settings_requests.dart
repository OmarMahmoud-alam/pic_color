import 'app_settings.dart';

class ReadSettingsRequest {
  const ReadSettingsRequest();
}

class SaveSettingsRequest {
  const SaveSettingsRequest(this.settings);

  final AppSettings settings;
}

/// Re-reads the store after the other engine changed it.
class ReloadSettingsRequest {
  const ReloadSettingsRequest();
}
