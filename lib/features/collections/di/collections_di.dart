import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/collections/data/repositories/collections_repository_impl.dart';
import 'package:pic_color/features/collections/domain/repositories/collections_repository.dart';

class CollectionsDI {
  const CollectionsDI._();

  static void setup() {
    sl.registerLazySingleton<CollectionsRepository>(
      () => CollectionsRepositoryImpl(sl(), sl(), sl(), sl()),
    );
  }
}
