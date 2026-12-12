import 'dart:async';

import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/collections/data/models/requests/collection_screen_requests.dart';
import 'package:pic_color/features/collections/domain/repositories/collections_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'collection_state.dart';

/// One collection's colors (F17).
class CollectionCubit extends SafeCubit<CollectionState> {
  CollectionCubit(this._repository, int id) : super(CollectionState(id: id));

  static final Logger _logger = Logger('CollectionCubit');

  final CollectionsRepository _repository;
  StreamSubscription<void>? _changes;

  /// Only the newest reload may emit, so a slow old one can't win.
  int _generation = 0;

  Future<void> load() async {
    final format = await _repository.format(
      const ReadCollectionsFormatRequest(),
    );
    format.fold(
      onSuccess: (format) => emit(state.copyWith(format: format)),
      onFailure: (failure) => _logger.warning(failure.message),
    );
    _changes ??= _repository.changes.listen((_) => unawaited(_reload()));
    await _reload();
  }

  Future<void> _reload() async {
    final generation = ++_generation;
    final request = CollectionColorsRequest(state.id);
    final collection = await _repository.collection(request);
    final colors = await _repository.colors(request);
    if (generation != _generation) return;
    collection.fold(
      onSuccess: (collection) => colors.fold(
        onSuccess: (colors) => emit(
          state.copyWith(
            status: collection == null
                ? RequestStatus.failure
                : RequestStatus.success,
            collection: collection,
            colors: colors,
            gone: collection == null,
          ),
        ),
        onFailure: _fail,
      ),
      onFailure: _fail,
    );
  }

  void _fail(Failure failure) {
    _logger.warning('Collection failed: ${failure.message}');
    emit(state.copyWith(status: RequestStatus.failure));
  }

  Future<void> remove(SavedColor color) => _run(
    () => _repository.remove(RemoveFromCollectionRequest(state.id, color.id)),
  );

  Future<void> rename(String name) =>
      _run(() => _repository.rename(RenameCollectionRequest(state.id, name)));

  Future<void> delete() =>
      _run(() => _repository.delete(DeleteCollectionRequest(state.id)));

  Future<void> copy(SavedColor color) => _run(
    () => _repository.copy(CopyCollectionColorRequest(state.valueOf(color))),
    notice: CollectionNotice.copied,
  );

  Future<void> _run(
    Future<ApiResult<Object?>> Function() action, {
    CollectionNotice? notice,
  }) async {
    final result = await action();
    result.fold(
      onSuccess: (_) {
        if (notice != null) _notify(notice);
      },
      onFailure: (failure) {
        _logger.warning(failure.message);
        _notify(CollectionNotice.failed);
      },
    );
    if (notice == null) await _reload();
  }

  void _notify(CollectionNotice notice) =>
      emit(state.copyWith(notice: notice, noticeId: state.noticeId + 1));

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
