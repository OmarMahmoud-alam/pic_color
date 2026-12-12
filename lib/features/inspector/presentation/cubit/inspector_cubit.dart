import 'dart:async';
import 'dart:ui' as ui;

import 'package:logging/logging.dart';

import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/inspector/data/models/requests/inspector_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';
import 'package:pic_color/features/inspector/domain/repositories/inspector_repository.dart';

part 'inspector_state.dart';

/// Shows one frozen frame and which mode works on it.
class InspectorCubit extends SafeCubit<InspectorState> {
  InspectorCubit(this._repository, this._screen)
    : super(const InspectorState()) {
    _rotation = _repository.configurationChanges.listen(
      (_) => emit(state.copyWith(exit: InspectorExit.close)),
    );
  }

  static final Logger _logger = Logger('InspectorCubit');

  final InspectorRepository _repository;
  final CapturedScreen _screen;
  late final StreamSubscription<void> _rotation;
  bool _reported = false;

  Future<void> load() async {
    final mode = await _repository.startMode(const ReadStartModeRequest());
    mode.fold(
      onSuccess: (mode) => emit(state.copyWith(mode: mode)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    emit(state.copyWith(decodeStatus: RequestStatus.loading));
    final result = await _repository.decode(_screen.frame);
    result.fold(
      onSuccess: (image) {
        if (isClosed) return image.dispose();
        emit(state.copyWith(decodeStatus: RequestStatus.success, image: image));
      },
      onFailure: (_) => emit(
        state.copyWith(
          decodeStatus: RequestStatus.failure,
          exit: InspectorExit.close,
        ),
      ),
    );
  }

  /// The ✕ button. (Not `close`, which disposes the cubit.)
  /// Switches mode and remembers it for next time (`overlay.lastMode`).
  Future<void> setMode(InspectorMode mode) async {
    if (mode == state.mode) return;
    emit(state.copyWith(mode: mode));
    final result = await _repository.saveMode(SaveModeRequest(mode));
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) => _logger.warning(failure.message),
    );
  }

  void requestClose() => emit(state.copyWith(exit: InspectorExit.close));

  /// "Capture again": the bubble cubit captures once this route pops.
  void requestCaptureAgain() =>
      emit(state.copyWith(exit: InspectorExit.captureAgain));

  /// Called after the first full-screen frame that paints the image.
  Future<void> frameShown() async {
    if (_reported) return;
    _reported = true;
    await _repository.reportFrozenShown();
  }

  @override
  Future<void> close() async {
    await _rotation.cancel();
    state.image?.dispose();
    return super.close();
  }
}
