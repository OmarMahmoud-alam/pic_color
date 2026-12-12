import 'package:pic_color/core/library/library.dart';

/// Puts [text] on the clipboard.
class CopyTextRequest {
  const CopyTextRequest(this.text);

  final String text;
}

/// Opens the system share sheet with [text].
class ShareTextRequest {
  const ShareTextRequest(this.text);

  final String text;
}

/// Puts a deleted color back (the "Undo" in the toast).
class RestoreColorRequest {
  const RestoreColorRequest(this.deleted);

  final DeletedColor deleted;
}

/// Puts a deleted palette back.
class RestorePaletteRequest {
  const RestorePaletteRequest(this.palette);

  final SavedPalette palette;
}

/// Moves a history entry into the saved colors (F09).
class SaveHistoryEntryRequest {
  const SaveHistoryEntryRequest(this.entry);

  final HistoryEntry entry;
}
