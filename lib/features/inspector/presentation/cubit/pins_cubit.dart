import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/data/models/requests/pins_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/picker_repository.dart';
import 'package:pic_color/features/inspector/domain/repositories/pins_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'pins_state.dart';

/// Pins mode (F10): a pin on each main color, computed once per frame.
class PinsCubit extends SafeCubit<PinsState> {
  PinsCubit(this._repository, this._picker, this._screen)
    : super(const PinsState());

  static final Logger _logger = Logger('PinsCubit');

  final PinsRepository _repository;
  final PickerRepository _picker;
  final CapturedScreen _screen;

  Future<void> load() async {
    if (!state.status.isInitial) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final settings = await _repository.settings(const ReadSettingsRequest());
    settings.fold(
      onSuccess: (settings) => emit(
        state.copyWith(format: settings.format, count: settings.paletteSize),
      ),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    final result = await _repository.locate(
      LocatePinsRequest(frame: _screen.frame, count: state.count),
    );
    result.fold(
      onSuccess: (pins) =>
          emit(state.copyWith(status: RequestStatus.success, pins: pins)),
      onFailure: (failure) {
        _logger.warning('Pins failed: ${failure.message}');
        emit(state.copyWith(status: RequestStatus.failure));
      },
    );
  }

  Future<void> copy(int index) async {
    final result = await _picker.copy(
      CopyColorRequest(state.valueOf(state.pins[index])),
    );
    result.fold(
      onSuccess: (_) => emit(state.copyWith(copiedIndex: index)),
      onFailure: (failure) =>
          _logger.warning('Copy failed: ${failure.message}'),
    );
  }
}
