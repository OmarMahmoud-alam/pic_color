import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/data/repositories/tools_repository_impl.dart';
import 'package:pic_color/features/inspector/domain/repositories/picker_repository.dart';
import 'package:pic_color/features/inspector/presentation/cubit/tools_cubit.dart';
import 'package:pic_color/translate/locale_keys.dart';

class _FakePicker implements PickerRepository {
  final List<String> copied = [];

  @override
  Future<ApiResult<void>> copy(CopyColorRequest request) async {
    copied.add(request.text);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<ColorFormat>> readFormat(ReadColorFormatRequest r) async =>
      const ApiResult.success(ColorFormat.hex);

  @override
  Future<ApiResult<void>> saveFormat(SaveColorFormatRequest r) async =>
      const ApiResult.success(null);

  @override
  Future<ApiResult<bool>> save(SavePickRequest r) async =>
      const ApiResult.success(true);

  @override
  Future<ApiResult<void>> addHistory(PickHistoryRequest r) async =>
      const ApiResult.success(null);

  final List<SpeakColorRequest> spoken = [];

  @override
  Future<ApiResult<void>> speak(SpeakColorRequest request) async {
    spoken.add(request);
    return const ApiResult.success(null);
  }
}

/// 200×100 at 320dpi (2px per dp): a black→white ramp on the top half;
/// on a grey bottom half, a red box (10..50, 60..90) and a blue box
/// (110..150, 60..90).
ScreenFrame _frame() {
  const width = 200, height = 100;
  final rgba = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final o = (y * width + x) * 4;
      var (r, g, b) = (128, 128, 128);
      if (y < 50) {
        final v = (x * 255 / (width - 1)).round();
        (r, g, b) = (v, v, v);
      } else if (y >= 60 && y < 90 && x >= 10 && x < 50) {
        (r, g, b) = (229, 57, 53);
      } else if (y >= 60 && y < 90 && x >= 110 && x < 150) {
        (r, g, b) = (30, 136, 229);
      }
      rgba
        ..[o] = r
        ..[o + 1] = g
        ..[o + 2] = b
        ..[o + 3] = 255;
    }
  }
  return ScreenFrame(width: width, height: height, densityDpi: 320, rgba: rgba);
}

void main() {
  late _FakePicker picker;
  late ToolsCubit cubit;

  setUp(() {
    picker = _FakePicker();
    cubit = ToolsCubit(
      const ToolsRepositoryImpl(),
      picker,
      CapturedScreen(frame: _frame()),
    );
  });

  tearDown(() => cubit.close());

  test(
    'gradient: a line across the ramp gives black to white, copyable',
    () async {
      expect(cubit.state.hintKey, LocaleKeys.toolsGradientHint);
      cubit
        ..startLine(0, 0.2)
        ..moveLine(1, 0.2);
      await cubit.endLine();
      expect(cubit.state.gradientStatus, RequestStatus.success);
      final gradient = cubit.state.shownGradient!;
      // 3×3 averaging at the edges: within ΔE 1 of black and white.
      expect(
        ColorDistance.ciede2000Between(
          gradient.stops.first.color,
          const ArgbColor(0xFF000000),
        ),
        lessThan(1),
      );
      expect(
        ColorDistance.ciede2000Between(
          gradient.stops.last.color,
          const ArgbColor(0xFFFFFFFF),
        ),
        lessThan(1),
      );

      await cubit.copyGradient(css: true);
      expect(picker.copied.single, startsWith('linear-gradient('));
      expect(cubit.state.copied, isTrue);

      // A new line clears the copied mark.
      cubit.startLine(0.5, 0.8);
      expect(cubit.state.copied, isFalse);
    },
  );

  test('gradient on a flat area says it is one color', () async {
    cubit
      ..startLine(0.3, 0.95)
      ..moveLine(0.5, 0.95);
    await cubit.endLine();
    expect(cubit.state.shownGradient, isNull);
    expect(cubit.state.hintKey, LocaleKeys.toolsGradientSolid);
  });

  test('ruler: two elements, their sizes and the gap in dp; a third tap '
      'starts over', () async {
    cubit.setTool(ToolKind.ruler);
    await cubit.measureAt(0.15, 0.75); // red
    await cubit.measureAt(0.65, 0.75); // blue
    expect(cubit.state.boxSizes, [
      '\u206620 × 15 dp\u2069',
      '\u206620 × 15 dp\u2069',
    ]);
    expect(cubit.state.gap, ('\u206630 dp\u2069', '\u20660 dp\u2069'));

    await cubit.measureAt(0.15, 0.75);
    expect(cubit.state.boxes, hasLength(1));
  });

  test('ruler: a free line is measured in dp', () {
    cubit
      ..setTool(ToolKind.ruler)
      ..startLine(0, 0.5)
      ..moveLine(0.3, 0.9);
    // 60 × 40 px = 30 × 20 dp, 36.1 dp long.
    expect(cubit.state.line, (
      '\u206636.1 dp\u2069',
      '\u206630 dp\u2069',
      '\u206620 dp\u2069',
    ));
  });

  test('grid: dp steps become pixels; switching tools keeps grid settings', () {
    cubit
      ..setTool(ToolKind.grid)
      ..setGridStep(16)
      ..setGridOpacity(0.05);
    expect(cubit.state.gridPixels, 32);
    expect(cubit.state.gridOpacity, 0.1);
    cubit
      ..setTool(ToolKind.ruler)
      ..setTool(ToolKind.grid);
    expect(cubit.state.gridStep, 16);
  });
}
