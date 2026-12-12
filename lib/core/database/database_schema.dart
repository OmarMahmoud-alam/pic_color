import 'package:sqflite/sqflite.dart';

/// Schema v1 — kept identical to `docs/DATA.md` §2.
abstract final class DatabaseSchema {
  static const int version = 2;
  static const String fileName = 'pic_color.db';

  static const String colors = 'colors';
  static const String palettes = 'palettes';
  static const String paletteSwatches = 'palette_swatches';
  static const String collections = 'collections';
  static const String collectionColors = 'collection_colors';
  static const String history = 'history';

  static const int historyLimit = 50;

  static const List<String> _v1 = [
    '''
CREATE TABLE $colors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  argb INTEGER NOT NULL,
  hex TEXT NOT NULL,
  source_package TEXT,
  source_label TEXT,
  x INTEGER,
  y INTEGER,
  note TEXT NOT NULL DEFAULT '',
  is_favorite INTEGER NOT NULL DEFAULT 0,
  thumbnail_path TEXT,
  created_at INTEGER NOT NULL
)''',
    'CREATE INDEX idx_colors_created ON $colors(created_at DESC)',
    'CREATE INDEX idx_colors_source ON $colors(source_package)',
    '''
CREATE TABLE $palettes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  source_package TEXT,
  source_label TEXT,
  is_favorite INTEGER NOT NULL DEFAULT 0,
  thumbnail_path TEXT,
  created_at INTEGER NOT NULL
)''',
    '''
CREATE TABLE $paletteSwatches (
  palette_id INTEGER NOT NULL REFERENCES $palettes(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  argb INTEGER NOT NULL,
  share REAL NOT NULL,
  PRIMARY KEY (palette_id, position)
)''',
    '''
CREATE TABLE $collections (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  sort_order INTEGER NOT NULL,
  created_at INTEGER NOT NULL
)''',
    '''
CREATE TABLE $collectionColors (
  collection_id INTEGER NOT NULL
    REFERENCES $collections(id) ON DELETE CASCADE,
  color_id INTEGER NOT NULL REFERENCES $colors(id) ON DELETE CASCADE,
  added_at INTEGER NOT NULL,
  PRIMARY KEY (collection_id, color_id)
)''',
    '''
CREATE TABLE $history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  argb INTEGER NOT NULL,
  source_package TEXT,
  created_at INTEGER NOT NULL
)''',
  ];

  /// Run after every history insert to keep only the newest rows.
  static const String trimHistory =
      'DELETE FROM $history WHERE id NOT IN '
      '(SELECT id FROM $history ORDER BY id DESC LIMIT $historyLimit)';

  /// v2 (F34): the source app's version on each palette.
  static const List<String> _v2 = [
    'ALTER TABLE $palettes ADD COLUMN source_version TEXT',
  ];

  static Future<void> create(Database db, int version) async {
    final batch = db.batch();
    for (final statement in [..._v1, ..._v2]) {
      batch.execute(statement);
    }
    await batch.commit(noResult: true);
  }

  static Future<void> upgrade(Database db, int from, int to) async {
    final batch = db.batch();
    if (from < 2) {
      for (final statement in _v2) {
        batch.execute(statement);
      }
    }
    await batch.commit(noResult: true);
  }
}
