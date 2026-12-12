import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// Wires the `logging` package up to an actual output sink.
///
/// Without a [Logger.root] listener the package silently drops every record,
/// so anything sent to a [Logger] — including the Dio request/response logs —
/// is invisible. Call once from `main()` before any request can fire.
///
/// Debug-only: release builds keep the default (no listener, nothing logged),
/// so request bodies and bearer tokens never reach production logs.
class AppLogger {
  const AppLogger._();

  static void init() {
    if (!kDebugMode) return;

    Logger.root.level = Level.ALL;
    Logger.root.onRecord.listen((record) {
      // `developer.log` over `print`: it survives long payloads without the
      // truncation the Android/iOS console applies to raw stdout.
      developer.log(
        record.message,
        time: record.time,
        name: record.loggerName,
        level: record.level.value,
        error: record.error,
        stackTrace: record.stackTrace,
      );
    });
  }
}
