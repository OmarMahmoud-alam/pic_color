import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/features/theme_diff/data/models/requests/theme_diff_requests.dart';
import 'package:pic_color/features/theme_diff/domain/entities/theme_diff_source.dart';
import 'package:pic_color/features/theme_diff/domain/repositories/theme_diff_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'theme_diff_state.dart';

/// Compares two palettes of one app across its versions (F34).
class ThemeDiffCubit extends SafeCubit<ThemeDiffState> {
  ThemeDiffCubit(this._repository, this._request)
    : super(const ThemeDiffState());

  static final Logger _logger = Logger('ThemeDiffCubit');

  final ThemeDiffRepository _repository;
  final LoadThemeDiffRequest _request;

  Future<void> load() async {
    final result = await _repository.load(_request);
    result.fold(
      onSuccess: (source) {
        if (source == null) {
          emit(state.copyWith(status: ThemeDiffStatus.missing));
          return;
        }
        emit(
          ThemeDiffState(
            status: ThemeDiffStatus.ready,
            source: source,
            otherId: source.others.firstOrNull?.id,
          ),
        );
      },
      onFailure: (failure) {
        _logger.warning('Loading the comparison failed: ${failure.message}');
        emit(state.copyWith(status: ThemeDiffStatus.missing));
      },
    );
  }

  void select(int otherId) => emit(state.copyWith(otherId: otherId));
}
