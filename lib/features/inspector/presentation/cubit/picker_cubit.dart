import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/domain/repositories/picker_repository.dart';

part 'picker_state.dart';

/// The eyedropper (F03) over one frozen frame: which pixel, which format,
/// and copying it. Reads pixels straight from the frame, never the screen.
class PickerCubit extends SafeCubit<PickerState> {
  PickerCubit(this._repository, this._screen)
    : super(
        _stateAt(
          _screen.frame,
          _screen.frame.width ~/ 2,
          _screen.frame.height ~/ 2,
        ),
      );

  /// Cells per side of the loupe grid (odd, so one is the centre).
  static const int loupeCells = 11;

  static final Logger _logger = Logger('PickerCubit');

  final PickerRepository _repository;
  final CapturedScreen _screen;

  ScreenFrame get _frame => _screen.frame;

  static PickerState _stateAt(ScreenFrame frame, int x, int y) => PickerState(
    x: x,
    y: y,
    color: frame.pixelAt(x, y),
    grid: frame.neighborhood(x, y, loupeCells),
    frameWidth: frame.width,
    frameHeight: frame.height,
  );

  Future<void> load() async {
    final result = await _repository.readFormat(const ReadColorFormatRequest());
    result.fold(
      onSuccess: (format) => emit(state.copyWith(format: format)),
      onFailure: (failure) =>
          _logger.warning('Reading the format failed: ${failure.message}'),
    );
  }

  /// The finger is over frame pixel ([x], [y]) (fractions allowed).
  void moveTo(double x, double y) => _pick(x.floor(), y.floor());

  /// The finger at ([dx], [dy]) on a view of [width]×[height] that shows
  /// the whole frame stretched to fit (the frozen view is 1:1 with the
  /// screen, so this is only the device pixel ratio).
  void moveToView(double dx, double dy, double width, double height) {
    if (width <= 0 || height <= 0) return;
    moveTo(dx * _frame.width / width, dy * _frame.height / height);
  }

  /// The finger lifted: says the color's name (F24) when speech is on.
  Future<void> speak(SpeakColorRequest request) async {
    final result = await _repository.speak(request);
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) =>
          _logger.warning('Speech failed: ${failure.message}'),
    );
  }

  /// One arrow press: one pixel in that direction.
  void nudge(int dx, int dy) => _pick(state.x + dx, state.y + dy);

  void _pick(int x, int y) {
    final clampedX = x.clamp(0, _frame.width - 1);
    final clampedY = y.clamp(0, _frame.height - 1);
    if (clampedX == state.x && clampedY == state.y) return;
    final next = _stateAt(_frame, clampedX, clampedY);
    emit(
      state.copyWith(
        x: next.x,
        y: next.y,
        color: next.color,
        grid: next.grid,
        clearCopied: true,
        saveStatus: RequestStatus.initial,
      ),
    );
  }

  /// Tapping the value: the next format, remembered for next time.
  Future<void> nextFormat() async {
    final formats = ColorFormat.values;
    final next = formats[(state.format.index + 1) % formats.length];
    emit(state.copyWith(format: next));
    final result = await _repository.saveFormat(SaveColorFormatRequest(next));
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) =>
          _logger.warning('Saving the format failed: ${failure.message}'),
    );
  }

  /// Copies the color in [format] (the chosen one when null).
  Future<void> copy([ColorFormat? format]) async {
    final text = state.valueIn(format ?? state.format);
    final result = await _repository.copy(CopyColorRequest(text));
    result.fold(
      onSuccess: (_) => emit(state.copyWith(copiedText: text)),
      onFailure: (failure) =>
          _logger.warning('Copy failed: ${failure.message}'),
    );
    await _recordHistory();
  }

  /// Saves the picked pixel to the library, with a small thumbnail (F04).
  /// A repeat of the last 10 s counts as saved: it already is.
  Future<void> save() async {
    if (state.saveStatus.isLoading || state.saveStatus.isSuccess) return;
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _repository.save(
      SavePickRequest(screen: _screen, x: state.x, y: state.y),
    );
    result.fold(
      onSuccess: (_) => emit(state.copyWith(saveStatus: RequestStatus.success)),
      onFailure: (failure) {
        _logger.warning('Save failed: ${failure.message}');
        emit(state.copyWith(saveStatus: RequestStatus.failure));
      },
    );
    await _recordHistory();
  }

  Future<void> _recordHistory() async {
    final result = await _repository.addHistory(
      PickHistoryRequest(
        color: state.color,
        sourcePackage: _screen.sourcePackage,
      ),
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) =>
          _logger.warning('History failed: ${failure.message}'),
    );
  }
}
