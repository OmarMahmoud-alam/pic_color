import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

/// The one SQLite connection. Only data sources touch [raw]. Both engines
/// open the same file; WAL keeps their reads and writes from blocking.
class AppDatabase {
  AppDatabase._(this.raw);

  final Database raw;

  static Future<AppDatabase> openDefault() async => open(
    factory: databaseFactory,
    path: p.join(await getDatabasesPath(), DatabaseSchema.fileName),
  );

  /// [factory] is swappable so tests run on `sqflite_common_ffi`.
  static Future<AppDatabase> open({
    required DatabaseFactory factory,
    required String path,
  }) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DatabaseSchema.version,
        onConfigure: _configure,
        onCreate: DatabaseSchema.create,
        onUpgrade: DatabaseSchema.upgrade,
      ),
    );
    return AppDatabase._(db);
  }

  static Future<void> _configure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
    // A query, not execute: the pragma returns the resulting mode as a row.
    await db.rawQuery('PRAGMA journal_mode = WAL');
  }

  Future<void> close() => raw.close();
}
