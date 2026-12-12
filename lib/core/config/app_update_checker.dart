import 'package:package_info_plus/package_info_plus.dart';

import 'package:pic_color/core/cache/local_storage.dart';
import 'app_config_service.dart';
import 'app_version.dart';

typedef InstalledVersionReader = Future<String> Function();

/// Decides whether the user should be told a newer version exists.
///
/// Advisory only: each newer version is announced once, and the app never
/// blocks on it.
class AppUpdateChecker {
  AppUpdateChecker(
    this._configService,
    this._localStorage, {
    InstalledVersionReader? installedVersion,
  }) : _installedVersion = installedVersion ?? _readInstalledVersion;

  final AppConfigService _configService;
  final LocalStorage _localStorage;
  final InstalledVersionReader _installedVersion;

  static const String _announcedKey = 'app_update.announced_version';

  /// The version to announce, or `null` when the install is current, the
  /// server sent none, or this version was already announced.
  Future<String?> versionToAnnounce() async {
    final latest = _configService.config.latestVersion;
    if (latest == null || latest.trim().isEmpty) return null;
    if (_localStorage.readString(_announcedKey) == latest) return null;

    final installed = AppVersion.parse(await _installedVersion());
    return AppVersion.parse(latest) > installed ? latest : null;
  }

  Future<void> markAnnounced(String version) =>
      _localStorage.writeString(_announcedKey, version);

  static Future<String> _readInstalledVersion() async =>
      (await PackageInfo.fromPlatform()).version;
}
