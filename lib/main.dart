import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/general/app_error_reporter.dart';
import 'core/general/app_logger.dart';
import 'core/locator/locator_setup.dart';
import 'core/locator/service_locator.dart';
import 'core/platform/library_widget_sync.dart';
import 'overlay_main.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.init();
  AppErrorReporter.init();
  // Restores the persisted locale and theme as part of DI.
  await setupLocator();
  // F29: keeps the home-screen widget in step with the library.
  sl<LibraryWidgetSync>();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const App());
}

/// Second engine, run by the bubble service (specs/001 research R6). Must
/// live in the root library so `DartEntrypoint("overlayMain")` finds it.
@pragma('vm:entry-point')
Future<void> overlayMain() => runOverlay();
