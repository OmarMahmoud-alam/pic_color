import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'package:pic_color/core/database/app_database.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'collections_data_source.dart';
import 'collections_data_source_impl.dart';
import 'color_library_data_source.dart';
import 'color_library_data_source_impl.dart';

/// Registers the database and the library in either engine's `sl`. Both
/// engines call it, so they open the same file (WAL, docs/DATA.md §2).
abstract final class LibraryLocator {
  static Future<void> register() async {
    final database = await AppDatabase.openDefault();
    sl.registerSingleton<AppDatabase>(database);
    final databases = await getDatabasesPath();
    sl.registerLazySingleton<ColorLibraryDataSource>(
      () => ColorLibraryDataSourceImpl(
        sl(),
        // `<app data>/files/thumbs`, next to `<app data>/databases`.
        thumbnailsDirectory: p.join(p.dirname(databases), 'files', 'thumbs'),
      ),
    );
    sl.registerLazySingleton<CollectionsDataSource>(
      () => CollectionsDataSourceImpl(sl()),
    );
  }
}
