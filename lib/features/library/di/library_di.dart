import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/library/data/repositories/library_repository_impl.dart';
import 'package:pic_color/features/library/domain/repositories/library_repository.dart';

class LibraryDI {
  const LibraryDI._();

  static void setup() {
    sl.registerLazySingleton<LibraryRepository>(
      () => LibraryRepositoryImpl(sl(), sl(), sl()),
    );
  }
}
