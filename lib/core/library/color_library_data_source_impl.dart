import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/database/app_database.dart';
import 'package:pic_color/core/database/database_schema.dart';
import 'color_library_data_source.dart';
import 'library_requests.dart';
import 'saved_color.dart';
import 'saved_palette.dart';

class ColorLibraryDataSourceImpl implements ColorLibraryDataSource {
  ColorLibraryDataSourceImpl(
    this._database, {
    required this.thumbnailsDirectory,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final AppDatabase _database;

  /// `<app files>/thumbs`; a row's PNG is deleted with the row.
  final String thumbnailsDirectory;
  final DateTime Function() _now;

  static const Duration duplicateWindow = Duration(seconds: 10);

  Database get _db => _database.raw;

  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  void _changed() => _changes.add(null);

  @override
  Future<SavedColor?> saveColor(SaveColorRequest request) async {
    final now = _now();
    final since = now.subtract(duplicateWindow).millisecondsSinceEpoch;
    final duplicates = await _db.query(
      DatabaseSchema.colors,
      columns: ['id'],
      where: request.sourcePackage == null
          ? 'argb = ? AND source_package IS NULL AND created_at >= ?'
          : 'argb = ? AND source_package = ? AND created_at >= ?',
      whereArgs: [request.color.value, ?request.sourcePackage, since],
      limit: 1,
    );
    if (duplicates.isNotEmpty) return null;

    final thumbnail = await _writeThumbnail(request.thumbnailPng, now);
    final row = {
      'argb': request.color.value,
      'hex': ColorFormatter.rgbDigits(request.color),
      'source_package': request.sourcePackage,
      'source_label': request.sourceLabel,
      'x': request.x,
      'y': request.y,
      'thumbnail_path': thumbnail,
      'created_at': now.millisecondsSinceEpoch,
    };
    final id = await _db.insert(DatabaseSchema.colors, row);
    _changed();
    return SavedColor.fromRow({...row, 'id': id, 'note': '', 'is_favorite': 0});
  }

  Future<String?> _writeThumbnail(List<int>? png, DateTime now) async {
    if (png == null || png.isEmpty) return null;
    final directory = Directory(thumbnailsDirectory);
    await directory.create(recursive: true);
    final file = File(
      p.join(directory.path, '${now.microsecondsSinceEpoch}.png'),
    );
    await file.writeAsBytes(png, flush: true);
    return file.path;
  }

  @override
  Future<void> addHistory(AddHistoryRequest request) async {
    await _db.transaction((txn) async {
      await txn.insert(DatabaseSchema.history, {
        'argb': request.color.value,
        'source_package': request.sourcePackage,
        'created_at': _now().millisecondsSinceEpoch,
      });
      await txn.rawDelete(
        'DELETE FROM ${DatabaseSchema.history} WHERE id NOT IN '
        '(SELECT id FROM ${DatabaseSchema.history} '
        'ORDER BY id DESC LIMIT ${DatabaseSchema.historyLimit})',
      );
    });
  }

  @override
  Future<List<SavedColor>> colors(ColorsPageRequest request) async {
    final where = <String>[];
    final args = <Object?>[];
    final query = request.query.trim();
    if (query.isNotEmpty) {
      final hex = query.replaceFirst('#', '').toUpperCase();
      final like = '%$query%';
      where.add(
        '(hex LIKE ? OR source_label LIKE ? OR source_package LIKE ? '
        'OR note LIKE ?)',
      );
      args.addAll(['%$hex%', like, like, like]);
    }
    if (request.favoritesOnly) where.add('is_favorite = 1');
    final order = switch (request.grouping) {
      LibraryGrouping.app =>
        "source_label IS NULL, LOWER(COALESCE(source_label, '')), "
            'created_at DESC',
      LibraryGrouping.date => 'created_at DESC',
    };
    final rows = await _db.query(
      DatabaseSchema.colors,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: '$order, id DESC',
      limit: request.pageSize,
      offset: (request.page - 1) * request.pageSize,
    );
    return rows.map(SavedColor.fromRow).toList();
  }

  @override
  Future<List<SavedColor>> recent(RecentColorsRequest request) async {
    final rows = await _db.query(
      DatabaseSchema.colors,
      orderBy: 'created_at DESC, id DESC',
      limit: request.limit,
    );
    return rows.map(SavedColor.fromRow).toList();
  }

  @override
  Future<List<HistoryEntry>> history(HistoryRequest request) async {
    final rows = await _db.query(
      DatabaseSchema.history,
      orderBy: 'id DESC',
      limit: DatabaseSchema.historyLimit,
    );
    return rows.map(HistoryEntry.fromRow).toList();
  }

  @override
  Future<void> clearHistory(ClearHistoryRequest request) async {
    await _db.delete(DatabaseSchema.history);
    _changed();
  }

  @override
  Future<void> setFavorite(SetFavoriteRequest request) async {
    await _db.update(
      DatabaseSchema.colors,
      {'is_favorite': request.isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [request.id],
    );
    _changed();
  }

  @override
  Future<void> updateNote(UpdateNoteRequest request) async {
    await _db.update(
      DatabaseSchema.colors,
      {'note': request.note.trim()},
      where: 'id = ?',
      whereArgs: [request.id],
    );
    _changed();
  }

  @override
  Future<DeletedColor?> delete(DeleteColorRequest request) async {
    final rows = await _db.query(
      DatabaseSchema.colors,
      where: 'id = ?',
      whereArgs: [request.id],
    );
    if (rows.isEmpty) return null;
    final color = SavedColor.fromRow(rows.first);
    List<int>? bytes;
    final path = color.thumbnailPath;
    if (path != null) {
      final file = File(path);
      if (file.existsSync()) {
        bytes = await file.readAsBytes();
        await file.delete();
      }
    }
    await _db.delete(
      DatabaseSchema.colors,
      where: 'id = ?',
      whereArgs: [request.id],
    );
    _changed();
    return DeletedColor(color, bytes);
  }

  @override
  Future<void> restore(DeletedColor deleted) async {
    final path = deleted.color.thumbnailPath;
    final bytes = deleted.thumbnail;
    if (path != null && bytes != null) {
      await File(path).parent.create(recursive: true);
      await File(path).writeAsBytes(bytes, flush: true);
    }
    await _db.insert(
      DatabaseSchema.colors,
      deleted.color.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _changed();
  }

  @override
  Future<SavedPalette> savePalette(SavePaletteRequest request) async {
    final now = _now();
    final id = await _db.transaction((txn) async {
      final id = await txn.insert(DatabaseSchema.palettes, {
        'name': request.sourceLabel ?? '',
        'source_package': request.sourcePackage,
        'source_label': request.sourceLabel,
        'source_version': request.sourceVersion,
        'created_at': now.millisecondsSinceEpoch,
      });
      await _insertSwatches(txn, id, request.swatches);
      return id;
    });
    _changed();
    return SavedPalette(
      id: id,
      name: request.sourceLabel ?? '',
      sourcePackage: request.sourcePackage,
      sourceLabel: request.sourceLabel,
      sourceVersion: request.sourceVersion,
      swatches: request.swatches,
      createdAt: now,
    );
  }

  static Future<void> _insertSwatches(
    Transaction txn,
    int paletteId,
    List<PaletteSwatch> swatches,
  ) async {
    for (var i = 0; i < swatches.length; i++) {
      await txn.insert(DatabaseSchema.paletteSwatches, {
        'palette_id': paletteId,
        'position': i,
        'argb': swatches[i].color.value,
        'share': swatches[i].share,
      });
    }
  }

  @override
  Future<void> pinPalette(PinPaletteRequest request) async {
    await _db.transaction((txn) async {
      await txn.update(DatabaseSchema.palettes, {'is_favorite': 0});
      if (request.pinned) {
        await txn.update(
          DatabaseSchema.palettes,
          {'is_favorite': 1},
          where: 'id = ?',
          whereArgs: [request.id],
        );
      }
    });
    _changed();
  }

  @override
  Future<List<SavedPalette>> palettes(PalettesRequest request) async {
    final rows = await _db.query(
      DatabaseSchema.palettes,
      where: request.id == null ? null : 'id = ?',
      whereArgs: request.id == null ? null : [request.id],
      orderBy: 'created_at DESC, id DESC',
      limit: request.limit,
    );
    if (rows.isEmpty) return const [];
    final ids = [for (final row in rows) row['id']! as int];
    final swatchRows = await _db.query(
      DatabaseSchema.paletteSwatches,
      where: 'palette_id IN (${List.filled(ids.length, '?').join(',')})',
      whereArgs: ids,
      orderBy: 'palette_id, position',
    );
    final swatches = <int, List<PaletteSwatch>>{};
    for (final row in swatchRows) {
      (swatches[row['palette_id']! as int] ??= []).add(
        PaletteSwatch(
          color: ArgbColor(row['argb']! as int),
          share: (row['share']! as num).toDouble(),
        ),
      );
    }
    return [
      for (final row in rows)
        SavedPalette(
          id: row['id']! as int,
          name: row['name'] as String? ?? '',
          sourcePackage: row['source_package'] as String?,
          sourceLabel: row['source_label'] as String?,
          isFavorite: row['is_favorite'] == 1,
          sourceVersion: row['source_version'] as String?,
          swatches: swatches[row['id']! as int] ?? const [],
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row['created_at']! as int,
          ),
        ),
    ];
  }

  @override
  Future<SavedPalette?> deletePalette(DeletePaletteRequest request) async {
    final all = await palettes(const PalettesRequest(limit: -1));
    final palette = all.where((item) => item.id == request.id).firstOrNull;
    if (palette == null) return null;
    await _db.delete(
      DatabaseSchema.palettes,
      where: 'id = ?',
      whereArgs: [request.id],
    );
    _changed();
    return palette;
  }

  @override
  Future<void> restorePalette(SavedPalette palette) async {
    await _db.transaction((txn) async {
      await txn.insert(DatabaseSchema.palettes, {
        'id': palette.id,
        'name': palette.name,
        'source_package': palette.sourcePackage,
        'source_label': palette.sourceLabel,
        'source_version': palette.sourceVersion,
        'created_at': palette.createdAt.millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await _insertSwatches(txn, palette.id, palette.swatches);
    });
    _changed();
  }
}
