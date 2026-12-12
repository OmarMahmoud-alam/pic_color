import 'dart:async';
import 'dart:ui' as ui;

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/platform/overlay_window.dart';
import 'package:pic_color/core/settings/settings_local_data_source.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/core/settings/color_format_local_data_source.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/picker_repository.dart';

class PickerRepositoryImpl implements PickerRepository {
  PickerRepositoryImpl(
    this._formats,
    this._window,
    this._library,
    this._bridge,
    this._settings,
  );

  final ColorFormatLocalDataSource _formats;
  final OverlayWindow _window;
  final ColorLibraryDataSource _library;
  final OverlayBridge _bridge;
  final SettingsLocalDataSource _settings;

  /// The thumbnail side in pixels (docs/DATA.md §2: ≤256px).
  static const int thumbnailSide = 256;

  @override
  Future<ApiResult<ColorFormat>> readFormat(ReadColorFormatRequest request) =>
      ErrorHandler.guard(() async => _formats.read(request));

  @override
  Future<ApiResult<void>> saveFormat(SaveColorFormatRequest request) =>
      ErrorHandler.guard(() => _formats.write(request));

  /// The overlay has no activity, so the service owns the clipboard.
  @override
  Future<ApiResult<void>> copy(CopyColorRequest request) =>
      ErrorHandler.guard(() async {
        await _window.copyToClipboard(request.text);
        await _haptic();
      });

  @override
  Future<ApiResult<bool>> save(SavePickRequest request) =>
      ErrorHandler.guard(() async {
        final frame = request.screen.frame;
        final saved = await _library.saveColor(
          SaveColorRequest(
            color: frame.pixelAt(request.x, request.y),
            sourcePackage: request.screen.sourcePackage,
            sourceLabel: request.screen.sourceLabel,
            x: request.x,
            y: request.y,
            thumbnailPng: await _png(
              frame.cropAround(request.x, request.y, thumbnailSide),
            ),
          ),
        );
        if (saved == null) return false;
        await _haptic();
        await _bridge.notifyLibraryChanged();
        return true;
      });

  @override
  Future<ApiResult<void>> addHistory(PickHistoryRequest request) =>
      ErrorHandler.guard(
        () => _library.addHistory(
          AddHistoryRequest(
            color: request.color,
            sourcePackage: request.sourcePackage,
          ),
        ),
      );

  @override
  Future<ApiResult<void>> speak(SpeakColorRequest request) =>
      ErrorHandler.guard(() async {
        if (!_settings.read(const ReadSettingsRequest()).speakColor) return;
        await _window.speak(request.text, request.languageCode);
      });

  Future<void> _haptic() async {
    if (_settings.read(const ReadSettingsRequest()).haptics) {
      await _window.haptic(HapticKind.light);
    }
  }

  /// Only this small crop is ever written to disk, never the frame.
  static Future<List<int>?> _png(ScreenFrame crop) async {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      crop.rgba,
      crop.width,
      crop.height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    final image = await completer.future;
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }
}
