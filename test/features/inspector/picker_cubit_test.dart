import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/picker_repository.dart';
import 'package:pic_color/features/inspector/domain/services/loupe_placement.dart';
import 'package:pic_color/features/inspector/presentation/cubit/picker_cubit.dart';

import '../../core/color/frame_fixtures.dart';

class _FakePickerRepository implements PickerRepository {
  ColorFormat saved = ColorFormat.rgb;
  final List<String> copies = [];
  bool failCopy = false;

  @override
  Future<ApiResult<ColorFormat>> readFormat(
    ReadColorFormatRequest request,
  ) async => ApiResult.success(saved);

  @override
  Future<ApiResult<void>> saveFormat(SaveColorFormatRequest request) async {
    saved = request.format;
    return const ApiResult.success(null);
  }

  final List<SavePickRequest> saves = [];
  final List<ArgbColor> history = [];
  bool duplicate = false;

  @override
  Future<ApiResult<bool>> save(SavePickRequest request) async {
    saves.add(request);
    return ApiResult.success(!duplicate);
  }

  @override
  Future<ApiResult<void>> addHistory(PickHistoryRequest request) async {
    history.add(request.color);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> copy(CopyColorRequest request) async {
    if (failCopy) return const ApiResult.failure(PlatformFailure());
    copies.add(request.text);
    return const ApiResult.success(null);
  }

  final List<SpeakColorRequest> spoken = [];

  @override
  Future<ApiResult<void>> speak(SpeakColorRequest request) async {
    spoken.add(request);
    return const ApiResult.success(null);
  }
}

void main() {
  const blue = ArgbColor(0xFF1DA1F2);
  const dark = ArgbColor(0xFF14171A);
  // 3 blue columns, then 2 dark ones; 10 rows.
  final frame = bandsFrame([(0xFF1DA1F2, 3), (0xFF14171A, 2)]);
  final screen = CapturedScreen(
    frame: frame,
    sourcePackage: 'com.x',
    sourceLabel: 'X',
  );
  late _FakePickerRepository repository;

  setUp(() => repository = _FakePickerRepository());

  test('starts on the centre pixel with the saved format', () async {
    final cubit = PickerCubit(repository, screen);
    expect((cubit.state.x, cubit.state.y), (2, 5));
    expect(cubit.state.color, blue);
    expect(cubit.state.grid, hasLength(121));
    await cubit.load();
    expect(cubit.state.format, ColorFormat.rgb);
    expect(cubit.state.value, 'rgb(29, 161, 242)');
    await cubit.close();
  });

  test('the color is exactly the pixel under the finger', () async {
    final cubit = PickerCubit(repository, screen)..moveTo(3.9, 0.2);
    expect((cubit.state.x, cubit.state.y), (3, 0));
    expect(cubit.state.color, dark);
    cubit.moveTo(2.99, 9.99);
    expect(cubit.state.color, blue);
    await cubit.close();
  });

  test('nudges one pixel and stays inside the frame', () async {
    final cubit = PickerCubit(repository, screen)..nudge(1, 0);
    expect(cubit.state.color, dark);
    for (var i = 0; i < 10; i++) {
      cubit.nudge(1, 1);
    }
    expect((cubit.state.x, cubit.state.y), (4, 9));
    await cubit.close();
  });

  test('the format cycles and is remembered', () async {
    final cubit = PickerCubit(repository, screen);
    await cubit.load();
    await cubit.nextFormat();
    expect(cubit.state.format, ColorFormat.hsl);
    expect(repository.saved, ColorFormat.hsl);
    expect(cubit.state.otherFormats, isNot(contains(ColorFormat.hsl)));
    await cubit.close();
  });

  test('copy puts the value on the clipboard until the pixel moves', () async {
    final cubit = PickerCubit(repository, screen);
    await cubit.copy();
    expect(repository.copies, ['#1DA1F2']);
    expect(cubit.state.justCopied, isTrue);
    await cubit.copy(ColorFormat.flutter);
    expect(repository.copies.last, 'Color(0xFF1DA1F2)');
    cubit.nudge(0, 1);
    expect(cubit.state.copiedText, isNull);
    await cubit.close();
  });

  test('save sends the picked pixel and its app, once per pixel', () async {
    final cubit = PickerCubit(repository, screen)..nudge(1, 0);
    await cubit.save();
    await cubit.save();
    expect(repository.saves, hasLength(1));
    expect((repository.saves.single.x, repository.saves.single.y), (3, 5));
    expect(repository.saves.single.screen.sourcePackage, 'com.x');
    expect(cubit.state.saveStatus.isSuccess, isTrue);
    expect(repository.history, [dark]);

    cubit.nudge(0, 1);
    expect(cubit.state.saveStatus.isInitial, isTrue);
    await cubit.close();
  });

  test('copy records the color in the history', () async {
    final cubit = PickerCubit(repository, screen);
    await cubit.copy();
    expect(repository.history, [blue]);
    await cubit.close();
  });

  test('a failed copy is not shown as copied', () async {
    repository.failCopy = true;
    final cubit = PickerCubit(repository, screen);
    await cubit.copy();
    expect(cubit.state.justCopied, isFalse);
    await cubit.close();
  });

  test('contrast grades follow WCAG normal text', () {
    final cubit = PickerCubit(repository, screen);
    expect(PickerState.gradeOf(cubit.state.onBlack), ContrastGrade.aaa);
    expect(PickerState.gradeOf(cubit.state.onWhite), ContrastGrade.fail);
  });

  group('LoupePlacement', () {
    test('above the finger when there is room', () {
      final spot = LoupePlacement.place(
        x: 200,
        y: 400,
        size: 120,
        gap: 40,
        screenWidth: 400,
        topLimit: 24,
      );
      expect(spot, (left: 140.0, top: 240.0));
    });

    test('below near the top, and never off the side', () {
      final spot = LoupePlacement.place(
        x: 5,
        y: 100,
        size: 120,
        gap: 40,
        screenWidth: 400,
        topLimit: 24,
      );
      expect(spot, (left: 0.0, top: 140.0));
    });
  });
}
