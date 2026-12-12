import 'package:pic_color/core/network/api_constants.dart';
import 'package:pic_color/core/network/api_consumer.dart';
import 'app_config.dart';

/// Fetches and holds the app's runtime config
/// (`GET general/api/v1/provider/init`).
///
/// Registered as a singleton and loaded once at bootstrap; [config] is read
/// live by [LocationTrackingService] on each start, so a config that lands
/// after tracking has begun applies from the next start.
abstract class AppConfigService {
  AppConfig get config;

  /// Never throws — config is advisory, and the built-in defaults keep the
  /// app fully usable when the endpoint is unreachable.
  Future<void> load();
}

class AppConfigServiceImpl implements AppConfigService {
  AppConfigServiceImpl(this._apiConsumer);

  final ApiConsumer _apiConsumer;

  AppConfig _config = const AppConfig();

  @override
  AppConfig get config => _config;

  @override
  Future<void> load() async {
    try {
      final response = await _apiConsumer.get(ApiConstants.appInit);
      _config = AppConfig.fromJson(response as Map<String, dynamic>?);
    } catch (_) {
      // Keep whatever config we already have (defaults on first launch).
    }
  }
}
