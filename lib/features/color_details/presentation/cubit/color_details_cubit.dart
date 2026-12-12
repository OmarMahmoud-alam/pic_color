import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/features/color_details/data/models/requests/color_details_requests.dart';
import 'package:pic_color/features/color_details/domain/entities/color_details.dart';
import 'package:pic_color/features/color_details/domain/repositories/color_details_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'color_details_state.dart';

/// One color's details (F18), comparison (F19) and seed theme (F20).
class ColorDetailsCubit extends SafeCubit<ColorDetailsState> {
  ColorDetailsCubit(this._repository, ArgbColor color)
    : super(ColorDetailsState(color: color.opaque));

  static final Logger _logger = Logger('ColorDetailsCubit');

  final ColorDetailsRepository _repository;

  Future<void> load() async {
    final format = await _repository.format(const ReadDetailsFormatRequest());
    format.fold(
      onSuccess: (format) => emit(state.copyWith(format: format)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    final details = await _repository.details(
      LoadColorDetailsRequest(state.color),
    );
    details.fold(
      onSuccess: (details) => emit(state.copyWith(details: details)),
      onFailure: (failure) {
        _logger.warning('Details failed: ${failure.message}');
        emit(state.copyWith(failed: true));
      },
    );
    final choices = await _repository.compareChoices(
      const CompareChoicesRequest(),
    );
    choices.fold(
      onSuccess: (choices) => emit(
        state.copyWith(
          choices: [
            for (final c in choices)
              if (c != state.color) c,
          ],
        ),
      ),
      onFailure: (failure) => _logger.warning(failure.message),
    );
  }

  Future<void> copy(String text) async {
    final result = await _repository.copy(CopyDetailRequest(text));
    result.fold(
      onSuccess: (_) =>
          emit(state.copyWith(copied: text, copyId: state.copyId + 1)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
  }

  void compareWith(ArgbColor color) =>
      emit(state.copyWith(compare: color.opaque, compareInvalid: false));

  /// From the text field; a bad code shows an error and keeps the last one.
  void compareHex(String text) {
    if (text.trim().isEmpty) {
      emit(state.copyWith(clearCompare: true, compareInvalid: false));
      return;
    }
    final color = ColorFormatter.parseHex(text);
    if (color == null) {
      emit(state.copyWith(compareInvalid: true));
      return;
    }
    compareWith(color);
  }

  void setSeedDark({required bool dark}) =>
      emit(state.copyWith(seedDark: dark));
}
