import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/picker_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'contrast_state.dart';

/// The contrast check (F13): the text color is fixed here, the background is
/// whatever the eyedropper points at, so moving it updates the result live.
class ContrastCubit extends SafeCubit<ContrastState> {
  ContrastCubit(this._picker) : super(const ContrastState());

  static final Logger _logger = Logger('ContrastCubit');

  final PickerRepository _picker;

  void start(ArgbColor text) =>
      emit(ContrastState(text: text.opaque, copyCount: state.copyCount));

  void stop() => emit(ContrastState(copyCount: state.copyCount));

  /// The color under the eyedropper becomes the text; the user then points
  /// at the new background.
  void swap(ArgbColor background) => start(background);

  Future<void> copy(ArgbColor color) async {
    final result = await _picker.copy(
      CopyColorRequest(ColorFormatter.format(color, ColorFormat.hex)),
    );
    result.fold(
      onSuccess: (_) =>
          emit(state.copyWith(copied: color, copyCount: state.copyCount + 1)),
      onFailure: (failure) =>
          _logger.warning('Copy failed: ${failure.message}'),
    );
  }
}
