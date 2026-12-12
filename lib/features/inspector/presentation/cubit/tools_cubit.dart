import 'dart:math' as math;

import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/picker_repository.dart';
import 'package:pic_color/features/inspector/domain/repositories/tools_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'tools_state.dart';

/// Tools mode (F21–F23). Points come in as fractions of the view, which
/// shows the frame 1:1, and are kept in frame pixels.
class ToolsCubit extends SafeCubit<ToolsState> {
  ToolsCubit(this._repository, this._picker, CapturedScreen screen)
    : _frame = screen.frame,
      super(
        ToolsState(
          frameWidth: screen.frame.width,
          frameHeight: screen.frame.height,
          densityDpi: screen.frame.densityDpi,
        ),
      );

  static final Logger _logger = Logger('ToolsCubit');

  final ToolsRepository _repository;
  final PickerRepository _picker;
  final ScreenFrame _frame;

  void setTool(ToolKind tool) {
    if (tool == state.tool) return;
    emit(ToolsState.reset(state, tool));
  }

  PixelPoint _toPixel(double fx, double fy) => (
    (fx * _frame.width).round().clamp(0, _frame.width - 1),
    (fy * _frame.height).round().clamp(0, _frame.height - 1),
  );

  void startLine(double fx, double fy) {
    final point = _toPixel(fx, fy);
    emit(
      state.copyWith(
        lineStart: point,
        lineEnd: point,
        gradientStatus: RequestStatus.initial,
        copied: false,
      ),
    );
  }

  void moveLine(double fx, double fy) {
    if (state.lineStart == null) return;
    emit(state.copyWith(lineEnd: _toPixel(fx, fy)));
  }

  /// The gradient tool reads the colors along the finished line.
  Future<void> endLine() async {
    final start = state.lineStart;
    final end = state.lineEnd;
    if (start == null || end == null || state.tool != ToolKind.gradient) {
      return;
    }
    emit(state.copyWith(gradientStatus: RequestStatus.loading));
    final result = await _repository.gradient(
      GradientRequest(
        frame: _frame,
        startX: start.$1,
        startY: start.$2,
        endX: end.$1,
        endY: end.$2,
      ),
    );
    // A newer line may have started meanwhile.
    if (state.lineStart != start || state.lineEnd != end) return;
    result.fold(
      onSuccess: (gradient) => emit(
        state.copyWith(
          gradient: gradient,
          gradientStatus: RequestStatus.success,
        ),
      ),
      onFailure: (failure) {
        _logger.warning('Gradient failed: ${failure.message}');
        emit(state.copyWith(gradientStatus: RequestStatus.failure));
      },
    );
  }

  /// Ruler: the element under the finger; a third tap starts over.
  Future<void> measureAt(double fx, double fy) async {
    final (x, y) = _toPixel(fx, fy);
    if (state.tool == ToolKind.vision) {
      emit(state.copyWith(probe: _frame.pixelAt(x, y)));
      return;
    }
    if (state.tool != ToolKind.ruler) return;
    final result = await _repository.region(
      RegionRequest(frame: _frame, x: x, y: y),
    );
    result.fold(
      onSuccess: (box) => emit(
        state.copyWith(
          boxes: state.boxes.length >= 2 ? [box] : [...state.boxes, box],
        ),
      ),
      onFailure: (failure) =>
          _logger.warning('Region failed: ${failure.message}'),
    );
  }

  void setVision(ColorVision vision) => emit(state.copyWith(vision: vision));

  void setGridStep(int step) => emit(state.copyWith(gridStep: step));

  void setGridOpacity(double opacity) =>
      emit(state.copyWith(gridOpacity: opacity.clamp(0.1, 1)));

  Future<void> copyGradient({required bool css}) async {
    final gradient = state.gradient;
    if (gradient == null) return;
    final result = await _picker.copy(
      CopyColorRequest(css ? gradient.toCss() : gradient.toFlutter()),
    );
    result.fold(
      onSuccess: (_) => emit(state.copyWith(copied: true)),
      onFailure: (failure) =>
          _logger.warning('Copy failed: ${failure.message}'),
    );
  }
}
