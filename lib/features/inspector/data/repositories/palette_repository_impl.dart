import 'dart:isolate';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/platform/overlay_window.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_local_data_source.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/palette_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/palette_repository.dart';

class PaletteRepositoryImpl implements PaletteRepository {
  PaletteRepositoryImpl(
    this._settings,
    this._library,
    this._window,
    this._bridge,
  );

  final SettingsLocalDataSource _settings;
  final ColorLibraryDataSource _library;
  final OverlayWindow _window;
  final OverlayBridge _bridge;

  /// docs/DATA.md §7: the longer side the frame is shrunk to first.
  /// k-means needs only the big areas.
  static const int sampleSide = 256;

  /// Every color needs small icons and thin lines to survive the shrink.
  static const int distinctSampleSide = 720;

  @override
  Future<ApiResult<AppSettings>> settings(ReadSettingsRequest request) =>
      ErrorHandler.guard(() async => _settings.read(request));

  /// Shrunk here (cheap), so only ~256 KB crosses into the isolate, not the
  /// whole frame.
  @override
  Future<ApiResult<List<PaletteSwatch>>> extract(
    ExtractPaletteRequest request,
  ) => ErrorHandler.guard(() {
    final maxColors = request.maxColors;
    if (request.all) {
      final sample = request.frame.downscaled(distinctSampleSide);
      return Isolate.run(
        () => PaletteExtractor.distinct(DistinctColorsRequest(frame: sample)),
      );
    }
    final small = request.frame.downscaled(sampleSide);
    return Isolate.run(
      () => PaletteExtractor.extract(
        PaletteRequest(frame: small, maxColors: maxColors),
      ),
    );
  });

  @override
  Future<ApiResult<void>> savePalette(SaveScreenPaletteRequest request) =>
      ErrorHandler.guard(() async {
        await _library.savePalette(
          SavePaletteRequest(
            swatches: request.swatches,
            sourcePackage: request.screen.sourcePackage,
            sourceLabel: request.screen.sourceLabel,
            sourceVersion: request.screen.sourceVersion,
          ),
        );
        await _haptic();
        await _bridge.notifyLibraryChanged();
      });

  @override
  Future<ApiResult<bool>> saveSwatch(SaveSwatchRequest request) =>
      ErrorHandler.guard(() async {
        final saved = await _library.saveColor(
          SaveColorRequest(
            color: request.color,
            sourcePackage: request.screen.sourcePackage,
            sourceLabel: request.screen.sourceLabel,
          ),
        );
        if (saved == null) return false;
        await _haptic();
        await _bridge.notifyLibraryChanged();
        return true;
      });

  @override
  Future<ApiResult<void>> copy(CopyColorRequest request) =>
      ErrorHandler.guard(() async {
        await _window.copyToClipboard(request.text);
        await _haptic();
      });

  Future<void> _haptic() async {
    if (_settings.read(const ReadSettingsRequest()).haptics) {
      await _window.haptic(HapticKind.light);
    }
  }
}
