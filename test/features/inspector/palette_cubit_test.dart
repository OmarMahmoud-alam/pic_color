import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/palette_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/palette_repository.dart';
import 'package:pic_color/features/inspector/presentation/cubit/palette_cubit.dart';

import '../../core/color/frame_fixtures.dart';

class _FakePaletteRepository implements PaletteRepository {
  final List<int> sizes = [];
  final List<bool> modes = [];
  final List<List<PaletteSwatch>> savedPalettes = [];
  final List<ArgbColor> savedSwatches = [];
  final List<String> copied = [];

  @override
  Future<ApiResult<AppSettings>> settings(ReadSettingsRequest request) async =>
      const ApiResult.success(
        AppSettings(paletteSize: 5, format: ColorFormat.android),
      );

  @override
  Future<ApiResult<List<PaletteSwatch>>> extract(
    ExtractPaletteRequest request,
  ) async {
    sizes.add(request.maxColors);
    modes.add(request.all);
    return ApiResult.success(
      PaletteExtractor.extract(
        PaletteRequest(frame: request.frame, maxColors: request.maxColors),
      ),
    );
  }

  @override
  Future<ApiResult<void>> savePalette(SaveScreenPaletteRequest request) async {
    savedPalettes.add(request.swatches);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<bool>> saveSwatch(SaveSwatchRequest request) async {
    savedSwatches.add(request.color);
    return const ApiResult.success(true);
  }

  @override
  Future<ApiResult<void>> copy(CopyColorRequest request) async {
    copied.add(request.text);
    return const ApiResult.success(null);
  }
}

void main() {
  final screen = CapturedScreen(
    frame: bandsFrame([(0xFF1DA1F2, 3), (0xFF14171A, 1)]),
    sourceLabel: 'X',
  );
  late _FakePaletteRepository repository;

  setUp(() => repository = _FakePaletteRepository());

  test('uses the palette size and format from settings', () async {
    final cubit = PaletteCubit(repository, screen);
    await cubit.load();
    expect(repository.sizes, [5]);
    expect(cubit.state.swatches.map((s) => s.color), const [
      ArgbColor(0xFF1DA1F2),
      ArgbColor(0xFF14171A),
    ]);
    expect(cubit.state.percentOf(cubit.state.swatches.first), '75%');
    await cubit.copy(0);
    expect(repository.copied, ['#FF1DA1F2']);
    expect(cubit.state.copiedIndex, 0);
    await cubit.close();
  });

  test('a palette is saved once; a swatch is saved alone', () async {
    final cubit = PaletteCubit(repository, screen);
    await cubit.load();
    await cubit.savePalette();
    await cubit.savePalette();
    expect(repository.savedPalettes, hasLength(1));
    expect(cubit.state.isSaved, isTrue);
    await cubit.saveSwatch(1);
    await cubit.saveSwatch(1);
    expect(repository.savedSwatches, const [ArgbColor(0xFF14171A)]);
    await cubit.close();
  });

  test('starts with every color; switching to top N starts fresh', () async {
    final cubit = PaletteCubit(repository, screen);
    await cubit.load();
    expect(cubit.state.showAll, isTrue);
    expect(cubit.state.topCount, 5);
    await cubit.saveSwatch(0);
    await cubit.setShowAll(all: false);
    await cubit.setShowAll(all: false);
    expect(repository.modes, [true, false]);
    expect(cubit.state.showAll, isFalse);
    expect(cubit.state.savedSwatches, isEmpty);
    expect(cubit.state.status.isSuccess, isTrue);
    await cubit.close();
  });
}
