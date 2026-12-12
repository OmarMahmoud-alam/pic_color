import 'dart:isolate';

import 'package:flutter/services.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/settings_local_data_source.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/color_details/data/models/requests/color_details_requests.dart';
import 'package:pic_color/features/color_details/domain/entities/color_details.dart';
import 'package:pic_color/features/color_details/domain/repositories/color_details_repository.dart';

class ColorDetailsRepositoryImpl implements ColorDetailsRepository {
  ColorDetailsRepositoryImpl(this._library, this._settings);

  final ColorLibraryDataSource _library;
  final SettingsLocalDataSource _settings;

  /// ~570 CIEDE2000 lookups and two HCT schemes: off the UI thread.
  @override
  Future<ApiResult<ColorDetails>> details(LoadColorDetailsRequest request) =>
      ErrorHandler.guard(() {
        final color = request.color;
        return Isolate.run(() => ColorDetails.of(color));
      });

  @override
  Future<ApiResult<ColorFormat>> format(ReadDetailsFormatRequest request) =>
      ErrorHandler.guard(
        () async => _settings.read(const ReadSettingsRequest()).format,
      );

  @override
  Future<ApiResult<List<ArgbColor>>> compareChoices(
    CompareChoicesRequest request,
  ) => ErrorHandler.guard(() async {
    final saved = await _library.recent(
      RecentColorsRequest(limit: request.limit),
    );
    return {for (final color in saved) color.color}.toList();
  });

  @override
  Future<ApiResult<void>> copy(CopyDetailRequest request) => ErrorHandler.guard(
    () => Clipboard.setData(ClipboardData(text: request.text)),
  );
}
