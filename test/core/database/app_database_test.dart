import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/database/app_database.dart';
import 'package:pic_color/core/database/database_schema.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase database;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => database.close());

  test('creates every v1 table', () async {
    final rows = await database.raw.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final names = rows.map((row) => row['name']).toSet();
    expect(
      names,
      containsAll([
        DatabaseSchema.colors,
        DatabaseSchema.palettes,
        DatabaseSchema.paletteSwatches,
        DatabaseSchema.collections,
        DatabaseSchema.collectionColors,
        DatabaseSchema.history,
      ]),
    );
  });

  test('deleting a palette cascades to its swatches', () async {
    final db = database.raw;
    final id = await db.insert(DatabaseSchema.palettes, {
      'name': 'X',
      'created_at': 0,
    });
    await db.insert(DatabaseSchema.paletteSwatches, {
      'palette_id': id,
      'position': 0,
      'argb': 0xFF1DA1F2,
      'share': 1.0,
    });
    await db.delete(DatabaseSchema.palettes, where: 'id = ?', whereArgs: [id]);
    expect(await db.query(DatabaseSchema.paletteSwatches), isEmpty);
  });

  test(
    'history keeps only the newest ${DatabaseSchema.historyLimit}',
    () async {
      final db = database.raw;
      for (var i = 0; i < DatabaseSchema.historyLimit + 5; i++) {
        await db.insert(DatabaseSchema.history, {'argb': i, 'created_at': i});
        await db.execute(DatabaseSchema.trimHistory);
      }
      final rows = await db.query(DatabaseSchema.history, orderBy: 'id');
      expect(rows.length, DatabaseSchema.historyLimit);
      expect(rows.first['argb'], 5);
    },
  );

  test('stored argb round-trips as an unsigned 32-bit value', () async {
    final db = database.raw;
    final id = await db.insert(DatabaseSchema.colors, {
      'argb': 0xFF1DA1F2,
      'hex': '1DA1F2',
      'created_at': 0,
    });
    final row = (await db.query(
      DatabaseSchema.colors,
      where: 'id = ?',
      whereArgs: [id],
    )).single;
    expect(row['argb'], 0xFF1DA1F2);
    expect(row['note'], '');
    expect(row['is_favorite'], 0);
  });
}
