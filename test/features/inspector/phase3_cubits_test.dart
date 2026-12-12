import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/highlight_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/pins_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/mask_field.dart';
import 'package:pic_color/features/inspector/domain/repositories/highlight_repository.dart';
import 'package:pic_color/features/inspector/domain/repositories/picker_repository.dart';
import 'package:pic_color/features/inspector/domain/repositories/pins_repository.dart';
import 'package:pic_color/features/inspector/presentation/cubit/contrast_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/highlight_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/pins_cubit.dart';
import 'package:pic_color/translate/locale_keys.dart';

import '../../core/color/frame_fixtures.dart';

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

class _FakePins implements PinsRepository {
  final List<int> counts = [];
  bool fail = false;

  @override
  Future<ApiResult<AppSettings>> settings(ReadSettingsRequest r) async =>
      const ApiResult.success(AppSettings(paletteSize: 6));

  @override
  Future<ApiResult<List<ScreenPin>>> locate(LocatePinsRequest r) async {
    counts.add(r.count);
    if (fail) return const ApiResult.failure(PlatformFailure());
    return const ApiResult.success([
      ScreenPin(color: ArgbColor(0xFF1DA1F2), x: 0.3, y: 0.5, share: 0.6),
      ScreenPin(color: ArgbColor(0xFFFFFFFF), x: 0.8, y: 0.5, share: 0.4),
    ]);
  }
}

class _FakeHighlight implements HighlightRepository {
  final List<ArgbColor> built = [];
  final List<double> rendered = [];

  /// When set, `build` waits for it (to test a late result).
  Completer<void>? gate;

  @override
  Future<ApiResult<MaskField>> build(BuildMaskRequest r) async {
    built.add(r.target);
    await gate?.future;
    final frame = bandsFrame([(r.target.value, 1), (0xFFE53935, 3)]);
    final field = ColorMask.distances(
      MaskFieldRequest(frame: frame, target: r.target),
    );
    return ApiResult.success(
      MaskField(distances: field, width: frame.width, height: frame.height),
    );
  }

  @override
  Future<ApiResult<ui.Image>> render(RenderMaskRequest r) async {
    rendered.add(r.threshold);
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      ColorMask.overlay(r.field.distances, r.threshold),
      r.field.width,
      r.field.height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return ApiResult.success(await completer.future);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final screen = CapturedScreen(
    frame: bandsFrame([(0xFF1DA1F2, 3), (0xFFFFFFFF, 2)]),
    sourceLabel: 'X',
  );

  group('pins', () {
    test('one pin per main color; long press copies its code', () async {
      final repository = _FakePins();
      final picker = _FakePicker();
      final cubit = PinsCubit(repository, picker, screen);
      expect(cubit.state.messageKey, LocaleKeys.pinsLoading);
      await cubit.load();
      expect(repository.counts, [6]);
      expect(cubit.state.pins, hasLength(2));
      expect(
        cubit.state.ringOf(cubit.state.pins[1]),
        const ArgbColor(0xFF000000),
      );
      expect(cubit.state.messageKey, LocaleKeys.pinsHint);
      await cubit.copy(0);
      expect(picker.copied, ['#1DA1F2']);
      expect(cubit.state.copiedIndex, 0);
      await cubit.close();
    });

    test('a failure says so', () async {
      final cubit = PinsCubit(_FakePins()..fail = true, _FakePicker(), screen);
      await cubit.load();
      expect(cubit.state.messageKey, LocaleKeys.pinsFailed);
      await cubit.close();
    });
  });

  group('highlight', () {
    test(
      'select builds once; thresholds only redraw; same color clears',
      () async {
        final repository = _FakeHighlight();
        final cubit = HighlightCubit(repository, screen);
        await cubit.select(const ArgbColor(0xFF1DA1F2));
        expect(cubit.state.isActive, isTrue);
        expect(cubit.state.image, isNotNull);
        expect(cubit.state.litLabel, '25%');
        await cubit.setThreshold(40);
        expect(cubit.state.threshold, HighlightState.maxThreshold);
        expect(repository.built, hasLength(1));
        expect(repository.rendered, [6, 30]);
        await cubit.select(const ArgbColor(0xFF1DA1F2));
        expect(cubit.state.isActive, isFalse);
        expect(cubit.state.image, isNull);
        await cubit.close();
      },
    );

    test('a late field for an old color is dropped', () async {
      final repository = _FakeHighlight()..gate = Completer<void>();
      final cubit = HighlightCubit(repository, screen);
      final first = cubit.select(const ArgbColor(0xFF1DA1F2));
      cubit.clear();
      repository.gate!.complete();
      await first;
      expect(cubit.state.isActive, isFalse);
      expect(repository.rendered, isEmpty);
      await cubit.close();
    });
  });

  group('contrast', () {
    test('levels, suggestion and copy against a live background', () async {
      final picker = _FakePicker();
      final cubit = ContrastCubit(picker);
      expect(cubit.state.isActive, isFalse);
      cubit.start(const ArgbColor(0xFF1DA1F2));
      const white = ArgbColor(0xFFFFFFFF);
      expect(cubit.state.resultOn(white).label, '2.82:1');
      expect(cubit.state.levelsOn(white).map((level) => level.passes), [
        false,
        false,
        false,
        false,
        false,
      ]);
      expect(cubit.state.failsOn(white), isTrue);
      final fix = cubit.state.suggestionOn(white)!;
      expect(
        cubit.state.suggestionTitleKey(white),
        LocaleKeys.contrastSuggestion,
      );
      await cubit.copy(fix);
      expect(picker.copied, [cubit.state.hexOf(fix)]);
      expect(cubit.state.copied, fix);
      // On a dark background the same blue passes AA: no suggestion.
      const dark = ArgbColor(0xFF14171A);
      expect(cubit.state.failsOn(dark), isFalse);
      expect(
        cubit.state.levelsOn(dark).first.resultKey,
        LocaleKeys.contrastPass,
      );
      cubit.swap(dark);
      expect(cubit.state.text, dark);
      cubit.stop();
      expect(cubit.state.isActive, isFalse);
      await cubit.close();
    });
  });
}
