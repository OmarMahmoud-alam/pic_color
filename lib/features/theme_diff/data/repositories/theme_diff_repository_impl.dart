import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/theme_diff/data/models/requests/theme_diff_requests.dart';
import 'package:pic_color/features/theme_diff/domain/entities/theme_diff_source.dart';
import 'package:pic_color/features/theme_diff/domain/repositories/theme_diff_repository.dart';

class ThemeDiffRepositoryImpl implements ThemeDiffRepository {
  const ThemeDiffRepositoryImpl(this._library);

  final ColorLibraryDataSource _library;

  @override
  Future<ApiResult<ThemeDiffSource?>> load(LoadThemeDiffRequest request) =>
      ErrorHandler.guard(() async {
        final all = await _library.palettes(const PalettesRequest());
        final palette = all.where((p) => p.id == request.paletteId);
        if (palette.isEmpty) return null;
        final base = palette.single;
        return ThemeDiffSource(
          palette: base,
          others: [
            for (final other in all)
              if (other.id != base.id &&
                  other.sourcePackage != null &&
                  other.sourcePackage == base.sourcePackage)
                other,
          ],
        );
      });
}
