import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_local_data_source_impl.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults match docs/DATA.md §3', () async {
    SharedPreferences.setMockInitialValues({});
    final source = SettingsLocalDataSourceImpl(
      await LocalStorage.ensureInitialized(),
    );
    expect(source.read(const ReadSettingsRequest()), const AppSettings());
  });

  test('writes round-trip and the palette size stays within 4–12', () async {
    SharedPreferences.setMockInitialValues({'settings.paletteSize': 40});
    final source = SettingsLocalDataSourceImpl(
      await LocalStorage.ensureInitialized(),
    );
    expect(source.read(const ReadSettingsRequest()).paletteSize, 12);
    const changed = AppSettings(
      format: ColorFormat.flutter,
      bubbleSize: BubbleSize.large,
      haptics: false,
      paletteSize: 5,
      reopenLastMode: false,
    );
    await source.write(const SaveSettingsRequest(changed));
    expect(source.read(const ReadSettingsRequest()), changed);
  });
}
