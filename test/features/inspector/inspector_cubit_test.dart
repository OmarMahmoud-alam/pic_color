import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/screen_frame.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/inspector/data/repositories/inspector_repository_impl.dart';
import 'package:pic_color/features/inspector/data/data_sources/inspector_mode_local_data_source.dart';
import 'package:pic_color/features/inspector/data/models/requests/inspector_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';
import 'package:pic_color/features/inspector/domain/repositories/inspector_repository.dart';
import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';
import 'package:pic_color/core/platform/platform.dart';

class _FakeWindow implements OverlayWindow {
  final rotations = StreamController<void>.broadcast();

  @override
  Stream<void> get configurationChanges => rotations.stream;
  @override
  Stream<void> get bubbleTaps => const Stream.empty();
  @override
  Stream<BubblePosition> get bubbleMoves => const Stream.empty();
  @override
  Stream<void> get stopRequests => const Stream.empty();
  @override
  Future<void> expand() async {}
  @override
  Future<void> collapse() async {}
  @override
  Future<void> moveBubble(BubblePosition position) async {}
  @override
  Future<void> setBubbleSize(int dp) async {}
  @override
  Future<void> copyToClipboard(String text) async {}
  @override
  Future<void> haptic(HapticKind kind) async {}
  @override
  Future<void> openApp({String? route}) async {}
  @override
  Future<void> setShakeEnabled({required bool enabled}) async {}
  @override
  Future<void> setSpeechEnabled({required bool enabled}) async {}
  @override
  Future<void> speak(String text, String languageCode) async {}
}

class _FakeCapture implements ScreenCaptureService {
  var reports = 0;

  @override
  Future<CapturedScreen> capture() => throw UnimplementedError();

  @override
  Future<void> reportFrozenShown() async => reports++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final screen = CapturedScreen(
    frame: ScreenFrame(
      width: 2,
      height: 1,
      densityDpi: 160,
      rgba: Uint8List.fromList([255, 0, 0, 255, 0, 0, 255, 255]),
    ),
  );

  late _FakeWindow window;
  late _FakeCapture capture;
  late InspectorRepository repository;

  setUp(() {
    window = _FakeWindow();
    capture = _FakeCapture();
    repository = InspectorRepositoryImpl(capture, window, _FakeModes());
  });

  test('opens on the remembered mode; switching saves it', () async {
    final failing = _FailingRepository(window);
    final cubit = InspectorCubit(failing, screen);
    await cubit.load();
    expect(cubit.state.mode, InspectorMode.palette);
    await cubit.setMode(InspectorMode.palette);
    await cubit.setMode(InspectorMode.picker);
    expect(cubit.state.mode, InspectorMode.picker);
    expect(failing.saved, [InspectorMode.picker]);
    await cubit.close();
  });

  // Real decoding (decodeImageFromPixels) needs the engine's raster thread,
  // which flutter_tester does not run here; it is covered on the device.
  test('shows the decoded frame', () async {
    final cubit = InspectorCubit(_DecodingRepository(window), screen);
    await cubit.load();
    expect(cubit.state.decodeStatus.isSuccess, isTrue);
    expect((cubit.state.image!.width, cubit.state.image!.height), (2, 1));
    await cubit.close();
  });

  test('drops the image on close', () async {
    final cubit = InspectorCubit(_DecodingRepository(window), screen);
    await cubit.load();
    final image = cubit.state.image!;
    await cubit.close();
    expect(image.debugDisposed, isTrue);
  });

  test('closes on configurationChanged', () async {
    final cubit = InspectorCubit(repository, screen);
    window.rotations.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.closeRequested, isTrue);
    await cubit.close();
  });

  test('the buttons set the exit the bubble reads', () async {
    final closing = InspectorCubit(repository, screen)..requestClose();
    expect(closing.state.exit, InspectorExit.close);
    await closing.close();

    final again = InspectorCubit(repository, screen)..requestCaptureAgain();
    expect(again.state.exit, InspectorExit.captureAgain);
    await again.close();
  });

  test('reports the frozen frame once', () async {
    final cubit = InspectorCubit(repository, screen);
    await cubit.frameShown();
    await cubit.frameShown();
    expect(capture.reports, 1);
    await cubit.close();
  });

  test('a failed decode asks to close', () async {
    final failing = _FailingRepository(window);
    final cubit = InspectorCubit(failing, screen);
    await cubit.load();
    expect(cubit.state.decodeStatus.isFailure, isTrue);
    expect(cubit.state.closeRequested, isTrue);
    await cubit.close();
  });
}

class _FailingRepository implements InspectorRepository {
  _FailingRepository(this._window);

  final _FakeWindow _window;

  @override
  Stream<void> get configurationChanges => _window.configurationChanges;

  @override
  Future<ApiResult<ui.Image>> decode(ScreenFrame frame) =>
      Future.value(const ApiResult.failure(UnknownFailure()));

  @override
  Future<ApiResult<void>> reportFrozenShown() async =>
      const ApiResult.success(null);

  @override
  Future<ApiResult<InspectorMode>> startMode(
    ReadStartModeRequest request,
  ) async => const ApiResult.success(InspectorMode.palette);

  final List<InspectorMode> saved = [];

  @override
  Future<ApiResult<void>> saveMode(SaveModeRequest request) async {
    saved.add(request.mode);
    return const ApiResult.success(null);
  }
}

class _FakeModes implements InspectorModeLocalDataSource {
  @override
  InspectorMode readStart(ReadStartModeRequest request) => InspectorMode.picker;

  @override
  Future<void> save(SaveModeRequest request) async {}
}

class _DecodingRepository extends _FailingRepository {
  _DecodingRepository(super.window);

  @override
  Future<ApiResult<ui.Image>> decode(ScreenFrame frame) async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(frame.width, frame.height);
    picture.dispose();
    return ApiResult.success(image);
  }
}
