import 'dart:async';

import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/features/home/domain/repositories/recent_colors_repository.dart';

part 'recent_colors_state.dart';

/// The last saved colors on Home; reloads when the overlay saves one.
class RecentColorsCubit extends SafeCubit<RecentColorsState> {
  RecentColorsCubit(this._repository) : super(const RecentColorsState()) {
    _changes = _repository.libraryChanges.listen((_) => unawaited(load()));
  }

  static final Logger _logger = Logger('RecentColorsCubit');
  static const int count = 4;

  final RecentColorsRepository _repository;
  late final StreamSubscription<void> _changes;

  Future<void> load() async {
    final format = await _repository.format(const ReadColorFormatRequest());
    format.fold(
      onSuccess: (format) => emit(state.copyWith(format: format)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    final result = await _repository.recent(
      const RecentColorsRequest(limit: count),
    );
    result.fold(
      onSuccess: (colors) =>
          emit(state.copyWith(colors: colors, status: RequestStatus.success)),
      onFailure: (failure) {
        _logger.warning('Recent colors failed: ${failure.message}');
        emit(state.copyWith(status: RequestStatus.failure));
      },
    );
  }

  Future<void> toggleFavorite(SavedColor color) async {
    final next = !color.isFavorite;
    final result = await _repository.setFavorite(
      SetFavoriteRequest(id: color.id, isFavorite: next),
    );
    result.fold(
      onSuccess: (_) => emit(
        state.copyWith(
          colors: [
            for (final item in state.colors)
              item.id == color.id ? item.copyWith(isFavorite: next) : item,
          ],
        ),
      ),
      onFailure: (failure) =>
          _logger.warning('Favorite failed: ${failure.message}'),
    );
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
