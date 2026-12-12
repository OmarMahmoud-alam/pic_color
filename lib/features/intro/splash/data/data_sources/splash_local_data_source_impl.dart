import 'package:pic_color/core/cache/secure_storage.dart';
import 'splash_local_data_source.dart';

class SplashLocalDataSourceImpl implements SplashLocalDataSource {
  SplashLocalDataSourceImpl(this._secureStorage);

  final SecureStorage _secureStorage;

  @override
  Future<bool> isOnboardingSeen() => _secureStorage.isOnboardingSeen();
}
