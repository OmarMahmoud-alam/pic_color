import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/permissions/data/data_sources/permissions_local_data_source.dart';
import 'package:pic_color/features/permissions/data/data_sources/permissions_local_data_source_impl.dart';
import 'package:pic_color/features/permissions/data/repositories/permissions_repository_impl.dart';
import 'package:pic_color/features/permissions/domain/repositories/permissions_repository.dart';

class PermissionsDI {
  const PermissionsDI._();

  static void setup() {
    sl.registerLazySingleton<PermissionsLocalDataSource>(
      () => PermissionsLocalDataSourceImpl(sl()),
    );
    sl.registerLazySingleton<PermissionsRepository>(
      () => PermissionsRepositoryImpl(sl(), sl(), sl()),
    );
  }
}
