import 'app_settings.dart';
import 'settings_requests.dart';

/// `settings.*` in docs/DATA.md §3. Both engines read it; only the app writes.
abstract class SettingsLocalDataSource {
  /// Fires after every write made in this engine.
  Stream<void> get changes;

  AppSettings read(ReadSettingsRequest request);

  Future<void> write(SaveSettingsRequest request);

  Future<void> reload(ReloadSettingsRequest request);
}
