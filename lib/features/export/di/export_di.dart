import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/export/data/repositories/export_repository_impl.dart';
import 'package:pic_color/features/export/domain/repositories/export_repository.dart';

class ExportDI {
  const ExportDI._();

  static void setup() {
    sl.registerLazySingleton<ExportRepository>(
      () => ExportRepositoryImpl(sl(), sl(), sl()),
    );
  }
}
