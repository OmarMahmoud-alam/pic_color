import 'package:pic_color/core/color/color.dart';

/// One saved color (`colors` table, docs/DATA.md §2).
class SavedColor {
  const SavedColor({
    required this.id,
    required this.color,
    required this.createdAt,
    this.sourcePackage,
    this.sourceLabel,
    this.x,
    this.y,
    this.note = '',
    this.isFavorite = false,
    this.thumbnailPath,
  });

  final int id;
  final ArgbColor color;
  final String? sourcePackage;
  final String? sourceLabel;
  final int? x;
  final int? y;
  final String note;
  final bool isFavorite;
  final String? thumbnailPath;
  final DateTime createdAt;

  factory SavedColor.fromRow(Map<String, Object?> row) => SavedColor(
    id: row['id']! as int,
    color: ArgbColor(row['argb']! as int),
    sourcePackage: row['source_package'] as String?,
    sourceLabel: row['source_label'] as String?,
    x: row['x'] as int?,
    y: row['y'] as int?,
    note: row['note'] as String? ?? '',
    isFavorite: (row['is_favorite'] as int? ?? 0) == 1,
    thumbnailPath: row['thumbnail_path'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
  );

  /// Every column, so a deleted row can be put back exactly (undo).
  Map<String, Object?> toRow() => {
    'id': id,
    'argb': color.value,
    'hex': ColorFormatter.rgbDigits(color),
    'source_package': sourcePackage,
    'source_label': sourceLabel,
    'x': x,
    'y': y,
    'note': note,
    'is_favorite': isFavorite ? 1 : 0,
    'thumbnail_path': thumbnailPath,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  SavedColor copyWith({String? note, bool? isFavorite}) => SavedColor(
    id: id,
    color: color,
    sourcePackage: sourcePackage,
    sourceLabel: sourceLabel,
    x: x,
    y: y,
    note: note ?? this.note,
    isFavorite: isFavorite ?? this.isFavorite,
    thumbnailPath: thumbnailPath,
    createdAt: createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is SavedColor &&
      other.id == id &&
      other.note == note &&
      other.isFavorite == isFavorite;

  @override
  int get hashCode => Object.hash(id, note, isFavorite);
}

/// One picked color, saved or not (`history` table, last 50).
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.color,
    required this.createdAt,
    this.sourcePackage,
  });

  final int id;
  final ArgbColor color;
  final String? sourcePackage;
  final DateTime createdAt;

  factory HistoryEntry.fromRow(Map<String, Object?> row) => HistoryEntry(
    id: row['id']! as int,
    color: ArgbColor(row['argb']! as int),
    sourcePackage: row['source_package'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
  );
}

/// A deleted color and its thumbnail bytes, kept so "Undo" restores both.
class DeletedColor {
  const DeletedColor(this.color, this.thumbnail);

  final SavedColor color;
  final List<int>? thumbnail;
}
