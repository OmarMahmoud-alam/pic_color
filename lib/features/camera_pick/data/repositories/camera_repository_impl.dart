import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/core/platform/photo_frame.dart';
import 'package:pic_color/features/camera_pick/data/models/requests/camera_requests.dart';
import 'package:pic_color/features/camera_pick/data/repositories/camera_pixel.dart';
import 'package:pic_color/features/camera_pick/domain/repositories/camera_repository.dart';

class CameraRepositoryImpl implements CameraRepository {
  static const Duration _liveEvery = Duration(milliseconds: 120);

  final StreamController<ArgbColor> _live = StreamController.broadcast();
  CameraController? _controller;
  DateTime _lastLive = DateTime(0);

  @override
  Stream<ArgbColor> get liveColors => _live.stream;

  @override
  Future<ApiResult<CameraController>> open(OpenCameraRequest request) async {
    final permission = request.ask
        ? await Permission.camera.request()
        : await Permission.camera.status;
    if (!permission.isGranted) {
      return const ApiResult.failure(PermissionFailure('camera'));
    }
    return ErrorHandler.guard(() async {
      await _release();
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
      await controller.startImageStream(_onImage);
      _controller = controller;
      return controller;
    });
  }

  void _onImage(CameraImage image) {
    final now = DateTime.now();
    if (now.difference(_lastLive) < _liveEvery || _live.isClosed) return;
    _lastLive = now;
    final color = CameraPixel.center(image);
    if (color != null) _live.add(color);
  }

  @override
  Future<ApiResult<CapturedScreen>> freeze(FreezeCameraRequest request) =>
      ErrorHandler.guard(() async {
        final controller = _controller!;
        if (controller.value.isStreamingImages) {
          await controller.stopImageStream();
        }
        final photo = await controller.takePicture();
        final Uint8List bytes;
        try {
          bytes = await photo.readAsBytes();
        } finally {
          final file = File(photo.path);
          if (await file.exists()) await file.delete();
        }
        return CapturedScreen(
          frame: await PhotoFrame.fit(bytes, request.frame),
          sourcePackage: CapturedScreen.cameraPackage,
        );
      });

  @override
  Future<ApiResult<void>> close(CloseCameraRequest request) =>
      ErrorHandler.guard(_release);

  @override
  Future<ApiResult<void>> openSettings(OpenCameraSettingsRequest request) =>
      ErrorHandler.guard(openAppSettings);

  Future<void> _release() async {
    final controller = _controller;
    _controller = null;
    if (controller == null) return;
    if (controller.value.isStreamingImages) await controller.stopImageStream();
    await controller.dispose();
  }

  @override
  Future<void> dispose() async {
    await _release();
    await _live.close();
  }
}
