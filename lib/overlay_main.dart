import 'package:flutter/material.dart';

import 'core/general/app_logger.dart';
import 'core/locator/overlay_locator.dart';
import 'overlay_app.dart';

/// Body of the overlay engine's entry point (`overlayMain` in main.dart),
/// started by `OverlayEngine.kt` when the bubble service starts.
Future<void> runOverlay() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.init();
  await OverlayLocator.init();
  runApp(const OverlayApp());
}
