import 'dart:async';

import 'package:logging/logging.dart';

import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/platform/overlay_status.dart';
import 'package:pic_color/features/home/domain/repositories/home_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'home_state.dart';

class HomeCubit extends SafeCubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState()) {
    _status = _repository.statusChanges.listen(
      (status) => emit(state.copyWith(bubble: status)),
    );
  }

  static final Logger _logger = Logger('HomeCubit');

  final HomeRepository _repository;
  late final StreamSubscription<OverlayStatus> _status;

  /// On open and on every resume: the bubble state, and whether a required
  /// permission was revoked meanwhile.
  Future<void> load() async {
    final granted = await _repository.hasRequiredPermissions();
    final missing = granted.fold(
      onSuccess: (granted) => !granted,
      onFailure: (failure) {
        _logger.warning('Permission check failed: ${failure.message}');
        return false;
      },
    );
    if (missing) {
      emit(state.copyWith(permissionsMissing: true));
      return;
    }
    final result = await _repository.status();
    result.fold(
      onSuccess: (status) => emit(state.copyWith(bubble: status)),
      onFailure: (failure) =>
          _logger.warning('Status read failed: ${failure.message}'),
    );
  }

  Future<void> toggle() async {
    if (state.toggleStatus.isLoading) return;
    emit(state.copyWith(toggleStatus: RequestStatus.loading));
    if (state.isOn) {
      final result = await _repository.stop();
      result.fold(
        onSuccess: (_) => emit(
          state.copyWith(
            toggleStatus: RequestStatus.success,
            bubble: OverlayStatus.stopped,
          ),
        ),
        onFailure: _fail,
      );
      return;
    }
    final result = await _repository.start();
    result.fold(
      onSuccess: (started) => emit(
        state.copyWith(
          toggleStatus: RequestStatus.success,
          permissionsMissing: !started,
          bubble: started ? OverlayStatus.starting : null,
        ),
      ),
      onFailure: _fail,
    );
  }

  void _fail(Failure failure) => emit(
    state.copyWith(
      toggleStatus: RequestStatus.failure,
      errorMessage: failure.message,
    ),
  );

  @override
  Future<void> close() async {
    await _status.cancel();
    return super.close();
  }
}
