import 'dart:async';

import 'package:logging/logging.dart';

import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/overlay_bubble/domain/repositories/bubble_appearance_repository.dart';

/// The bubble's size; follows the app's settings while the bubble runs.
class BubbleAppearanceCubit extends SafeCubit<BubbleSize> {
  BubbleAppearanceCubit(this._repository) : super(BubbleSize.medium) {
    _changes = _repository.settingsChanges.listen((_) => unawaited(apply()));
  }

  static final Logger _logger = Logger('BubbleAppearanceCubit');

  final BubbleAppearanceRepository _repository;
  late final StreamSubscription<void> _changes;

  Future<void> apply() async {
    final result = await _repository.apply(const ReloadSettingsRequest());
    result.fold(
      onSuccess: emit,
      onFailure: (failure) =>
          _logger.warning('Bubble size failed: ${failure.message}'),
    );
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
