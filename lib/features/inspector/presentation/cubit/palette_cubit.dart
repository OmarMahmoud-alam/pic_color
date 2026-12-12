import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/palette_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/palette_repository.dart';

part 'palette_state.dart';

/// The whole screen's palette (F06), computed once per frame.
class PaletteCubit extends SafeCubit<PaletteState> {
  PaletteCubit(this._repository, this._screen) : super(const PaletteState());

  static final Logger _logger = Logger('PaletteCubit');

  final PaletteRepository _repository;
  final CapturedScreen _screen;

  Future<void> load() async {
    if (!state.status.isInitial) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final settings = await _repository.settings(const ReadSettingsRequest());
    settings.fold(
      onSuccess: (settings) => emit(
        state.copyWith(format: settings.format, topCount: settings.paletteSize),
      ),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    await _extract();
  }

  /// "All colors" or the main [PaletteState.topCount]; a fresh list, so
  /// nothing in it is saved or copied yet.
  Future<void> setShowAll({required bool all}) async {
    if (state.showAll == all || state.status.isLoading) return;
    emit(
      PaletteState(
        status: RequestStatus.loading,
        format: state.format,
        topCount: state.topCount,
        showAll: all,
      ),
    );
    await _extract();
  }

  Future<void> _extract() async {
    final result = await _repository.extract(
      ExtractPaletteRequest(
        frame: _screen.frame,
        maxColors: state.topCount,
        all: state.showAll,
      ),
    );
    result.fold(
      onSuccess: (swatches) => emit(
        state.copyWith(status: RequestStatus.success, swatches: swatches),
      ),
      onFailure: (failure) {
        _logger.warning('Palette failed: ${failure.message}');
        emit(state.copyWith(status: RequestStatus.failure));
      },
    );
  }

  Future<void> savePalette() async {
    if (!state.canSave) return;
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _repository.savePalette(
      SaveScreenPaletteRequest(screen: _screen, swatches: state.swatches),
    );
    result.fold(
      onSuccess: (_) => emit(state.copyWith(saveStatus: RequestStatus.success)),
      onFailure: (failure) {
        _logger.warning('Palette save failed: ${failure.message}');
        emit(state.copyWith(saveStatus: RequestStatus.initial));
      },
    );
  }

  /// A repeat of the last 10 s counts as saved: it already is.
  Future<void> saveSwatch(int index) async {
    if (state.savedSwatches.contains(index)) return;
    final result = await _repository.saveSwatch(
      SaveSwatchRequest(screen: _screen, color: state.swatches[index].color),
    );
    result.fold(
      onSuccess: (_) =>
          emit(state.copyWith(savedSwatches: {...state.savedSwatches, index})),
      onFailure: (failure) =>
          _logger.warning('Swatch save failed: ${failure.message}'),
    );
  }

  Future<void> copy(int index) async {
    final result = await _repository.copy(
      CopyColorRequest(state.valueOf(state.swatches[index])),
    );
    result.fold(
      onSuccess: (_) => emit(state.copyWith(copiedIndex: index)),
      onFailure: (failure) =>
          _logger.warning('Copy failed: ${failure.message}'),
    );
  }
}
