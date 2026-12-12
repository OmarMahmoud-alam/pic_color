import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

// Crashlytics — DISABLED. To re-enable: restore `firebase_crashlytics` in
// pubspec.yaml, run `flutterfire configure`, apply the
// `com.google.firebase.crashlytics` Gradle plugin, then uncomment the import
// and the two `FirebaseCrashlytics` lines below.
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Routes every uncaught error — framework (build/layout/paint) and async
/// (futures, platform channels) — to one place.
///
/// Call once from `main()`, right after [AppLogger.init].
class AppErrorReporter {
  const AppErrorReporter._();

  static final Logger _logger = Logger('AppErrorReporter');

  static void init() {
    FlutterError.onError = _onFlutterError;
    PlatformDispatcher.instance.onError = _onUncaughtError;
  }

  static void _onFlutterError(FlutterErrorDetails details) {
    // Keeps the red screen and the formatted console dump in debug.
    FlutterError.presentError(details);
    _logger.severe(
      details.exceptionAsString(),
      details.exception,
      details.stack,
    );
    // FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  }

  static bool _onUncaughtError(Object error, StackTrace stackTrace) {
    _logger.severe('Uncaught error', error, stackTrace);
    // FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
    return true;
  }
}
