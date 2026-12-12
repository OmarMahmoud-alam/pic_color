import 'package:logging/logging.dart';

import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/features/permissions/data/models/permission_step.dart';
import 'package:pic_color/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'permissions_state.dart';

class PermissionsCubit extends SafeCubit<PermissionsState> {
  PermissionsCubit(this._repository) : super(const PermissionsState());

  static final Logger _logger = Logger('PermissionsCubit');

  final PermissionsRepository _repository;

  Future<void> load() async {
    if (state.loadStatus.isLoading) return;
    emit(
      state.copyWith(
        loadStatus: RequestStatus.loading,
        onlyMissing: _repository.completedOnce,
      ),
    );
    final result = await _repository.loadSteps();
    result.fold(
      onSuccess: (steps) => emit(
        state.copyWith(
          loadStatus: RequestStatus.success,
          steps: steps,
          missingOnOpen: {
            for (final step in steps)
              if (!step.isGranted) step.kind,
          },
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          loadStatus: RequestStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  /// Called when the app comes back from a system screen. Silent: the cards
  /// flip without a spinner, and a failed read keeps the last known steps.
  Future<void> refresh() async {
    if (!state.loadStatus.isSuccess) return load();
    final result = await _repository.loadSteps();
    result.fold(
      onSuccess: (steps) {
        if (!_sameSteps(steps, state.steps)) {
          emit(state.copyWith(steps: steps));
        }
      },
      onFailure: (failure) =>
          _logger.warning('Permission refresh failed: ${failure.message}'),
    );
  }

  Future<void> allow(PermissionKind kind) async {
    // Notifications answer in place, so read them again right away; the
    // other steps come back through [refresh] on resume.
    final result = await _repository.allow(kind);
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) =>
          _logger.warning('Opening $kind failed: ${failure.message}'),
    );
    if (kind == PermissionKind.notifications) await refresh();
  }

  Future<void> start() async {
    if (!state.canStart || state.startStatus.isLoading) return;
    emit(state.copyWith(startStatus: RequestStatus.loading));
    final result = await _repository.startBubble();
    result.fold(
      onSuccess: (started) => emit(
        state.copyWith(
          startStatus: started ? RequestStatus.success : RequestStatus.failure,
          errorMessage: started ? null : LocaleKeys.homeMissingPermission,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          startStatus: RequestStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}

bool _sameSteps(List<PermissionStep> a, List<PermissionStep> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
