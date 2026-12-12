import 'dart:async';

import 'package:camera/camera.dart';
import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/camera_pick/data/models/requests/camera_requests.dart';
import 'package:pic_color/features/camera_pick/domain/repositories/camera_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'camera_pick_state.dart';

/// The camera mode (F26): a live preview with the color under the reticle;
/// a tap freezes a frame that opens in the inspector like a capture.
class CameraPickCubit extends SafeCubit<CameraPickState> {
  CameraPickCubit(this._repository) : super(const CameraPickState()) {
    _live = _repository.liveColors.listen(
      (color) => emit(state.copyWith(live: color)),
    );
  }

  static final Logger _logger = Logger('CameraPickCubit');

  final CameraRepository _repository;
  late final StreamSubscription<ArgbColor> _live;

  Future<void> open([
    OpenCameraRequest request = const OpenCameraRequest(),
  ]) async {
    if (state.status.isLoading) return;
    emit(
      state.copyWith(
        status: RequestStatus.loading,
        clearController: true,
        paused: false,
      ),
    );
    final result = await _repository.open(request);
    result.fold(
      onSuccess: (controller) => emit(
        state.copyWith(status: RequestStatus.success, controller: controller),
      ),
      onFailure: (failure) {
        _logger.warning('Opening the camera failed: ${failure.message}');
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            denied: failure is PermissionFailure,
          ),
        );
      },
    );
  }

  Future<void> freeze(FreezeCameraRequest request) async {
    if (!state.status.isSuccess || state.freezing) return;
    emit(state.copyWith(freezing: true));
    final result = await _repository.freeze(request);
    await result.fold(
      onSuccess: (screen) async {
        // The inspector has the frame: the camera is not needed meanwhile.
        await _repository.close(const CloseCameraRequest());
        emit(
          state.copyWith(
            freezing: false,
            status: RequestStatus.initial,
            clearController: true,
            screen: screen,
            openId: state.openId + 1,
          ),
        );
      },
      onFailure: (failure) async {
        _logger.warning('Freezing failed: ${failure.message}');
        emit(state.copyWith(freezing: false, failedId: state.failedId + 1));
        await open();
      },
    );
  }

  /// The app went to the background: the camera is released. (The
  /// permission dialog does this too, while the camera is still opening:
  /// then there is nothing to release.)
  Future<void> pause() async {
    if (state.controller == null) return;
    emit(
      state.copyWith(
        status: RequestStatus.initial,
        clearController: true,
        paused: true,
      ),
    );
    final result = await _repository.close(const CloseCameraRequest());
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) => _logger.warning(failure.message),
    );
  }

  /// The app is back: restarts a camera [pause] released, or, after a
  /// refusal, checks (without asking again) whether it was granted in the
  /// system settings meanwhile.
  Future<void> resume() async {
    if (state.paused) return open();
    if (state.status.isFailure && state.denied) {
      return open(const OpenCameraRequest(ask: false));
    }
  }

  Future<void> openSettings() async {
    final result = await _repository.openSettings(
      const OpenCameraSettingsRequest(),
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) => _logger.warning(failure.message),
    );
  }

  @override
  Future<void> close() async {
    await _live.cancel();
    await _repository.dispose();
    return super.close();
  }
}
