import 'library_requests.dart';
import 'saved_color.dart';
import 'saved_palette.dart';

/// The color library on disk, shared by the overlay (writes) and the app
/// (reads and edits). The only code that touches the library tables.
abstract class ColorLibraryDataSource {
  /// Fires after every write made in this engine.
  Stream<void> get changes;

  /// Null when the same color from the same app was saved in the last
  /// [ColorLibraryDataSourceImpl.duplicateWindow] (F04).
  Future<SavedColor?> saveColor(SaveColorRequest request);

  Future<void> addHistory(AddHistoryRequest request);

  /// One page; fewer than `pageSize` items means it is the last one.
  Future<List<SavedColor>> colors(ColorsPageRequest request);

  Future<List<SavedColor>> recent(RecentColorsRequest request);

  Future<List<HistoryEntry>> history(HistoryRequest request);

  Future<void> clearHistory(ClearHistoryRequest request);

  Future<void> setFavorite(SetFavoriteRequest request);

  Future<void> updateNote(UpdateNoteRequest request);

  /// Null when the row is already gone.
  Future<DeletedColor?> delete(DeleteColorRequest request);

  Future<void> restore(DeletedColor deleted);

  Future<SavedPalette> savePalette(SavePaletteRequest request);

  Future<List<SavedPalette>> palettes(PalettesRequest request);

  /// Null when the palette is already gone; the result restores it.
  Future<SavedPalette?> deletePalette(DeletePaletteRequest request);

  Future<void> pinPalette(PinPaletteRequest request);

  Future<void> restorePalette(SavedPalette palette);
}
