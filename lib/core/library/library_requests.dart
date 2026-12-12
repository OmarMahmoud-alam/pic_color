import 'package:pic_color/core/color/color.dart';

/// How the colors list is ordered and headed.
enum LibraryGrouping { app, date }

class SaveColorRequest {
  const SaveColorRequest({
    required this.color,
    this.sourcePackage,
    this.sourceLabel,
    this.x,
    this.y,
    this.thumbnailPng,
  });

  final ArgbColor color;
  final String? sourcePackage;
  final String? sourceLabel;
  final int? x;
  final int? y;

  /// ≤256px PNG of the area around the pixel; never the whole frame.
  final List<int>? thumbnailPng;
}

class AddHistoryRequest {
  const AddHistoryRequest({required this.color, this.sourcePackage});

  final ArgbColor color;
  final String? sourcePackage;
}

class ColorsPageRequest {
  const ColorsPageRequest({
    this.page = 1,
    this.pageSize = 50,
    this.query = '',
    this.favoritesOnly = false,
    this.grouping = LibraryGrouping.app,
  });

  final int page;
  final int pageSize;

  /// Matches the hex (any case, with or without `#`), the app or the note.
  final String query;
  final bool favoritesOnly;
  final LibraryGrouping grouping;
}

class RecentColorsRequest {
  const RecentColorsRequest({this.limit = 8});

  final int limit;
}

/// "امسح السجل": the last 50 picks go; saved colors stay.
class ClearHistoryRequest {
  const ClearHistoryRequest();
}

class HistoryRequest {
  const HistoryRequest();
}

class SetFavoriteRequest {
  const SetFavoriteRequest({required this.id, required this.isFavorite});

  final int id;
  final bool isFavorite;
}

class UpdateNoteRequest {
  const UpdateNoteRequest({required this.id, required this.note});

  final int id;
  final String note;
}

class DeleteColorRequest {
  const DeleteColorRequest(this.id);

  final int id;
}

/// Saves a whole screen palette (F06).
class SavePaletteRequest {
  const SavePaletteRequest({
    required this.swatches,
    this.sourcePackage,
    this.sourceLabel,
    this.sourceVersion,
  });

  final List<PaletteSwatch> swatches;
  final String? sourcePackage;
  final String? sourceLabel;
  final String? sourceVersion;
}

class PalettesRequest {
  const PalettesRequest({this.limit = 200, this.id});

  final int limit;

  /// Only this palette (the export screen, F15).
  final int? id;
}

/// Pins [id] to the home-screen widget, or unpins it (F29). Only one
/// palette is pinned at a time.
class PinPaletteRequest {
  const PinPaletteRequest({required this.id, required this.pinned});

  final int id;
  final bool pinned;
}

class DeletePaletteRequest {
  const DeletePaletteRequest(this.id);

  final int id;
}
