import 'dart:isolate';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_local_data_source.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/pins_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/pins_repository.dart';

class PinsRepositoryImpl implements PinsRepository {
  PinsRepositoryImpl(this._settings);

  final SettingsLocalDataSource _settings;

  /// Enough for the palette and for regions a finger can point at.
  static const int sampleSide = 256;

  @override
  Future<ApiResult<AppSettings>> settings(ReadSettingsRequest request) =>
      ErrorHandler.guard(() async => _settings.read(request));

  /// Palette and pins in one isolate trip, on one shrunk copy.
  @override
  Future<ApiResult<List<ScreenPin>>> locate(LocatePinsRequest request) =>
      ErrorHandler.guard(() {
        final small = request.frame.downscaled(sampleSide);
        final count = request.count;
        return Isolate.run(() {
          final swatches = PaletteExtractor.extract(
            PaletteRequest(frame: small, maxColors: count),
          );
          return PinLocator.locate(
            PinRequest(
              frame: small,
              colors: [for (final swatch in swatches) swatch.color],
            ),
          );
        });
      });
}
