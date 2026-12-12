import 'dart:ui' as ui;

import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/inspector/data/models/requests/highlight_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/mask_field.dart';
import 'package:pic_color/features/inspector/domain/repositories/highlight_repository.dart';

part 'highlight_state.dart';

/// "Light up one color" (F11), shared by the palette and the pins: the
/// field is built once per color, each threshold only redraws the layer.
class HighlightCubit extends SafeCubit<HighlightState> {
  HighlightCubit(this._repository, this._screen)
    : super(const HighlightState());

  static final Logger _logger = Logger('HighlightCubit');

  final HighlightRepository _repository;
  final CapturedScreen _screen;

  /// Bumped by every select/clear/threshold; late results are dropped.
  int _generation = 0;

  /// The same color again turns the highlight off.
  Future<void> select(ArgbColor color) async {
    if (state.target == color) return clear();
    final generation = ++_generation;
    _replaceImage(null);
    emit(
      HighlightState(
        target: color,
        threshold: state.threshold,
        status: RequestStatus.loading,
      ),
    );
    final result = await _repository.build(
      BuildMaskRequest(frame: _screen.frame, target: color),
    );
    if (generation != _generation) return;
    await result.fold<Future<void>>(
      onSuccess: (field) async {
        emit(state.copyWith(field: field));
        await _render(generation);
      },
      onFailure: (failure) async {
        _logger.warning('Highlight failed: ${failure.message}');
        emit(state.copyWith(status: RequestStatus.failure));
      },
    );
  }

  Future<void> setThreshold(double threshold) async {
    final value = threshold.clamp(
      HighlightState.minThreshold,
      HighlightState.maxThreshold,
    );
    if (value == state.threshold) return;
    final generation = ++_generation;
    emit(state.copyWith(threshold: value));
    if (state.field != null) await _render(generation);
  }

  void clear() {
    _generation++;
    _replaceImage(null);
    emit(HighlightState(threshold: state.threshold));
  }

  Future<void> _render(int generation) async {
    final field = state.field!;
    final result = await _repository.render(
      RenderMaskRequest(field: field, threshold: state.threshold),
    );
    result.fold(
      onSuccess: (image) {
        if (generation != _generation || isClosed) return image.dispose();
        _replaceImage(image);
        emit(
          state.copyWith(
            status: RequestStatus.success,
            image: image,
            litShare: ColorMask.litShare(field.distances, state.threshold),
          ),
        );
      },
      onFailure: (failure) {
        _logger.warning('Mask render failed: ${failure.message}');
        emit(state.copyWith(status: RequestStatus.failure));
      },
    );
  }

  /// The old layer is disposed a frame later, after nothing paints it.
  void _replaceImage(ui.Image? next) {
    final old = state.image;
    if (old != null && old != next) {
      Future<void>.delayed(const Duration(milliseconds: 100), old.dispose);
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    state.image?.dispose();
    return super.close();
  }
}
