import 'dart:async';

import 'package:sqflite/sqflite.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/database/app_database.dart';
import 'package:pic_color/core/database/database_schema.dart';
import 'collections_data_source.dart';
import 'collections_requests.dart';
import 'color_collection.dart';
import 'saved_color.dart';

class CollectionsDataSourceImpl implements CollectionsDataSource {
  CollectionsDataSourceImpl(this._database, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _database;
  final DateTime Function() _now;

  Database get _db => _database.raw;

  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  void _changed() => _changes.add(null);

  static const String _countSql =
      '(SELECT COUNT(*) FROM ${DatabaseSchema.collectionColors} cc '
      'WHERE cc.collection_id = c.id) AS color_count';

  @override
  Future<List<ColorCollection>> collections(CollectionsRequest request) async {
    final rows = await _db.rawQuery(
      'SELECT c.*, $_countSql FROM ${DatabaseSchema.collections} c '
      'ORDER BY c.sort_order, c.id',
    );
    if (rows.isEmpty) return const [];
    final previews = await _previews(request.previewSize);
    return [for (final row in rows) _fromRow(row, previews[row['id']])];
  }

  @override
  Future<ColorCollection?> collection(CollectionColorsRequest request) async {
    final rows = await _db.rawQuery(
      'SELECT c.*, $_countSql FROM ${DatabaseSchema.collections} c '
      'WHERE c.id = ?',
      [request.id],
    );
    return rows.isEmpty ? null : _fromRow(rows.first, null);
  }

  /// The newest [size] colors of every collection, in one query.
  Future<Map<Object?, List<ArgbColor>>> _previews(int size) async {
    final rows = await _db.rawQuery(
      'SELECT cc.collection_id, k.argb FROM ${DatabaseSchema.collectionColors} cc '
      'JOIN ${DatabaseSchema.colors} k ON k.id = cc.color_id '
      'ORDER BY cc.collection_id, cc.added_at DESC, k.id DESC',
    );
    final previews = <Object?, List<ArgbColor>>{};
    for (final row in rows) {
      final list = previews[row['collection_id']] ??= [];
      if (list.length < size) list.add(ArgbColor(row['argb']! as int));
    }
    return previews;
  }

  static ColorCollection _fromRow(
    Map<String, Object?> row,
    List<ArgbColor>? preview,
  ) => ColorCollection(
    id: row['id']! as int,
    name: row['name']! as String,
    sortOrder: row['sort_order']! as int,
    colorCount: row['color_count']! as int,
    preview: preview ?? const [],
  );

  @override
  Future<ColorCollection?> create(CreateCollectionRequest request) async {
    final name = request.name.trim();
    if (name.isEmpty) return null;
    final last = await _db.rawQuery(
      'SELECT COALESCE(MAX(sort_order), -1) AS last '
      'FROM ${DatabaseSchema.collections}',
    );
    final order = (last.first['last']! as int) + 1;
    final id = await _db.insert(DatabaseSchema.collections, {
      'name': name,
      'sort_order': order,
      'created_at': _now().millisecondsSinceEpoch,
    });
    _changed();
    return ColorCollection(id: id, name: name, sortOrder: order, colorCount: 0);
  }

  @override
  Future<void> rename(RenameCollectionRequest request) async {
    final name = request.name.trim();
    if (name.isEmpty) return;
    await _db.update(
      DatabaseSchema.collections,
      {'name': name},
      where: 'id = ?',
      whereArgs: [request.id],
    );
    _changed();
  }

  @override
  Future<void> delete(DeleteCollectionRequest request) async {
    await _db.delete(
      DatabaseSchema.collections,
      where: 'id = ?',
      whereArgs: [request.id],
    );
    _changed();
  }

  @override
  Future<void> reorder(ReorderCollectionsRequest request) async {
    await _db.transaction((txn) async {
      for (var i = 0; i < request.ids.length; i++) {
        await txn.update(
          DatabaseSchema.collections,
          {'sort_order': i},
          where: 'id = ?',
          whereArgs: [request.ids[i]],
        );
      }
    });
    _changed();
  }

  @override
  Future<List<SavedColor>> colors(CollectionColorsRequest request) async {
    final rows = await _db.rawQuery(
      'SELECT k.* FROM ${DatabaseSchema.colors} k '
      'JOIN ${DatabaseSchema.collectionColors} cc ON cc.color_id = k.id '
      'WHERE cc.collection_id = ? ORDER BY cc.added_at DESC, k.id DESC',
      [request.id],
    );
    return [for (final row in rows) SavedColor.fromRow(row)];
  }

  @override
  Future<Set<int>> collectionsOf(CollectionsOfColorRequest request) async {
    final rows = await _db.query(
      DatabaseSchema.collectionColors,
      columns: ['collection_id'],
      where: 'color_id = ?',
      whereArgs: [request.colorId],
    );
    return {for (final row in rows) row['collection_id']! as int};
  }

  @override
  Future<void> setCollectionsOf(SetColorCollectionsRequest request) async {
    final now = _now().millisecondsSinceEpoch;
    await _db.transaction((txn) async {
      final rows = await txn.query(
        DatabaseSchema.collectionColors,
        columns: ['collection_id'],
        where: 'color_id = ?',
        whereArgs: [request.colorId],
      );
      final current = {for (final row in rows) row['collection_id']! as int};
      for (final id in current.difference(request.collectionIds)) {
        await txn.delete(
          DatabaseSchema.collectionColors,
          where: 'collection_id = ? AND color_id = ?',
          whereArgs: [id, request.colorId],
        );
      }
      for (final id in request.collectionIds.difference(current)) {
        await txn.insert(DatabaseSchema.collectionColors, {
          'collection_id': id,
          'color_id': request.colorId,
          'added_at': now,
        });
      }
    });
    _changed();
  }

  @override
  Future<void> remove(RemoveFromCollectionRequest request) async {
    await _db.delete(
      DatabaseSchema.collectionColors,
      where: 'collection_id = ? AND color_id = ?',
      whereArgs: [request.collectionId, request.colorId],
    );
    _changed();
  }
}
