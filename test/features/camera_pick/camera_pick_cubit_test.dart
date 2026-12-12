import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/core/platform/photo_frame.dart';
import 'package:pic_color/features/camera_pick/data/models/requests/camera_requests.dart';
import 'package:pic_color/features/camera_pick/domain/repositories/camera_repository.dart';
import 'package:pic_color/features/camera_pick/presentation/cubit/camera_pick_cubit.dart';
import 'package:pic_color/translate/locale_keys.dart';

class _FakeCameraRepository implements CameraRepository {
  final StreamController<ArgbColor> live = StreamController.broadcast();
  bool deny = false;
  bool failFreeze = false;
  int opened = 0;
  final List<bool> asked = [];
  int closed = 0;
  bool disposed = false;

  static final CameraController controller = CameraController(
    const CameraDescription(
      name: '0',
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 90,
    ),
    ResolutionPreset.low,
  );

  @override
  Stream<ArgbColor> get liveColors => live.stream;

  @override
  Future<ApiResult<CameraController>> open(OpenCameraRequest request) async {
    opened++;
    asked.add(request.ask);
    if (deny) return const ApiResult.failure(PermissionFailure('camera'));
    return ApiResult.success(controller);
  }

  @override
  Future<ApiResult<CapturedScreen>> freeze(FreezeCameraRequest request) async {
    if (failFreeze) return const ApiResult.failure(PlatformFailure());
    return ApiResult.success(
      CapturedScreen(
        frame: ScreenFrame(
          width: 1,
          height: 1,
          densityDpi: 420,
          rgba: Uint8List.fromList([255, 0, 0, 255]),
        ),
        sourcePackage: CapturedScreen.cameraPackage,
      ),
    );
  }

  @override
  Future<ApiResult<void>> close(CloseCameraRequest request) async {
    closed++;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> openSettings(
    OpenCameraSettingsRequest request,
  ) async => const ApiResult.success(null);

  @override
  Future<void> dispose() async {
    disposed = true;
    await live.close();
  }
}

const _freeze = FreezeCameraRequest(
  PhotoFrameRequest(width: 1080, height: 2400, densityDpi: 420),
);

void main() {
  test('opens, shows the live color, freezes into a camera frame', () async {
    final repository = _FakeCameraRepository();
    final cubit = CameraPickCubit(repository);
    await cubit.open();
    expect(cubit.state.status.isSuccess, isTrue);
    expect(cubit.state.controller, isNotNull);

    repository.live.add(const ArgbColor(0xFF1D9DF2));
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.liveHex, '#1D9DF2');

    await cubit.freeze(_freeze);
    expect(cubit.state.openId, 1);
    expect(cubit.state.screen!.sourcePackage, CapturedScreen.cameraPackage);
    expect(
      cubit.state.controller,
      isNull,
      reason: 'released for the inspector',
    );
    expect(repository.closed, 1);

    await cubit.close();
    expect(repository.disposed, isTrue);
  });

  test('a refused permission asks for the settings', () async {
    final repository = _FakeCameraRepository()..deny = true;
    final cubit = CameraPickCubit(repository);
    await cubit.open();
    expect(cubit.state.status.isFailure, isTrue);
    expect(cubit.state.errorKey, LocaleKeys.cameraDenied);
    await cubit.close();
  });

  test('a failed freeze tells the user and restarts the camera', () async {
    final repository = _FakeCameraRepository()..failFreeze = true;
    final cubit = CameraPickCubit(repository);
    await cubit.open();
    await cubit.freeze(_freeze);
    expect(cubit.state.failedId, 1);
    expect(cubit.state.openId, 0);
    expect(repository.opened, 2);
    expect(cubit.state.status.isSuccess, isTrue);
    await cubit.close();
  });

  test(
    'resume restarts only a paused camera; a refusal is not asked again',
    () async {
      final repository = _FakeCameraRepository()..deny = true;
      final cubit = CameraPickCubit(repository);
      await cubit.open();
      await cubit.pause();
      expect(repository.closed, 0, reason: 'nothing was running');
      await cubit.resume();
      expect(repository.asked, [true, false]);

      repository.deny = false;
      await cubit.resume();
      expect(cubit.state.status.isSuccess, isTrue);
      await cubit.pause();
      expect(cubit.state.paused, isTrue);
      await cubit.resume();
      expect(cubit.state.status.isSuccess, isTrue);
      expect(repository.asked.last, isTrue);
      await cubit.close();
    },
  );
}
