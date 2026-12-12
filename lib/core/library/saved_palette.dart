import 'package:pic_color/core/color/color.dart';

/// One saved palette (`palettes` + `palette_swatches`, docs/DATA.md §2).
class SavedPalette {
  const SavedPalette({
    required this.id,
    required this.swatches,
    required this.createdAt,
    this.name = '',
    this.sourcePackage,
    this.sourceLabel,
    this.isFavorite = false,
    this.sourceVersion,
  });

  final int id;
  final String name;
  final String? sourcePackage;
  final String? sourceLabel;

  /// The app's `versionName` when it was saved (F34).
  final String? sourceVersion;

  /// The one palette the home-screen widget shows (F29).
  final bool isFavorite;

  /// Largest share first.
  final List<PaletteSwatch> swatches;
  final DateTime createdAt;
}
