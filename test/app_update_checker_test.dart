import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/config/app_config.dart';
import 'package:pic_color/core/config/app_config_service.dart';
import 'package:pic_color/core/config/app_update_checker.dart';
import 'package:pic_color/core/config/app_version.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FixedConfig implements AppConfigService {
  _FixedConfig(this.config);

  @override
  final AppConfig config;

  @override
  Future<void> load() async {}
}

Future<AppUpdateChecker> _checker({
  String? latest,
  String installed = '1.2.0',
}) async {
  SharedPreferences.setMockInitialValues({});
  return AppUpdateChecker(
    _FixedConfig(AppConfig(latestVersion: latest)),
    await LocalStorage.ensureInitialized(),
    installedVersion: () async => installed,
  );
}

void main() {
  group('AppVersion', () {
    test('compares numerically, ignoring build and pre-release', () {
      expect(AppVersion.parse('1.10.0') > AppVersion.parse('1.9.9'), isTrue);
      expect(AppVersion.parse('2.0+15') > AppVersion.parse('2.0.0'), isFalse);
      expect(
        AppVersion.parse('1.2.1-beta') > AppVersion.parse('1.2.0'),
        isTrue,
      );
    });
  });

  group('AppUpdateChecker', () {
    test('announces a newer version once', () async {
      final checker = await _checker(latest: '1.3.0');
      expect(await checker.versionToAnnounce(), '1.3.0');
      await checker.markAnnounced('1.3.0');
      expect(await checker.versionToAnnounce(), isNull);
    });

    test('stays quiet when current or unknown', () async {
      expect(
        await (await _checker(latest: '1.2.0')).versionToAnnounce(),
        isNull,
      );
      expect(await (await _checker()).versionToAnnounce(), isNull);
    });
  });
}
