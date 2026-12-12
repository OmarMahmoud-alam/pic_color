import 'dart:async';

import 'package:logging/logging.dart';

import 'package:pic_color/core/library/library.dart';

import 'overlay_bridge.dart';

/// Main app only: any library change (save, favourite, delete) refreshes
/// the home-screen widget (F29). The overlay engine already reports its
/// own saves.
class LibraryWidgetSync {
  LibraryWidgetSync(this._library, this._bridge);

  static final Logger _logger = Logger('LibraryWidgetSync');

  final ColorLibraryDataSource _library;
  final OverlayBridge _bridge;
  StreamSubscription<void>? _changes;

  void start() {
    _changes ??= _library.changes.listen((_) => unawaited(_notify()));
  }

  Future<void> _notify() async {
    try {
      await _bridge.notifyLibraryChanged();
    } on Exception catch (error) {
      _logger.warning('Widget refresh failed: $error');
    }
  }
}
