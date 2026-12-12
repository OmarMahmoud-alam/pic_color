import 'dart:async';

import 'package:logging/logging.dart';

import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/collections/domain/repositories/collections_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'collections_state.dart';

/// The list of collections (F17): create, rename, delete, drag to sort.
class CollectionsCubit extends SafeCubit<CollectionsState> {
  CollectionsCubit(this._repository) : super(const CollectionsState());

  static final Logger _logger = Logger('CollectionsCubit');

  final CollectionsRepository _repository;
  StreamSubscription<void>? _changes;

  /// Only the newest reload may emit, so a slow old one can't win.
  int _generation = 0;

  Future<void> load() async {
    _changes ??= _repository.changes.listen((_) => unawaited(_reload()));
    await _reload();
  }

  Future<void> _reload() async {
    final generation = ++_generation;
    final result = await _repository.collections(const CollectionsRequest());
    if (generation != _generation) return;
    result.fold(
      onSuccess: (list) => emit(
        state.copyWith(status: RequestStatus.success, collections: list),
      ),
      onFailure: (failure) {
        _logger.warning('Collections failed: ${failure.message}');
        emit(state.copyWith(status: RequestStatus.failure));
      },
    );
  }

  Future<void> create(String name) =>
      _run(() => _repository.create(CreateCollectionRequest(name)));

  Future<void> rename(ColorCollection collection, String name) => _run(
    () => _repository.rename(RenameCollectionRequest(collection.id, name)),
  );

  Future<void> delete(ColorCollection collection) =>
      _run(() => _repository.delete(DeleteCollectionRequest(collection.id)));

  /// [to] is the final index. Moves at once on screen, then saves; a
  /// failed save reloads.
  Future<void> reorder(int from, int to) async {
    final list = [...state.collections];
    final moved = list.removeAt(from);
    list.insert(to, moved);
    emit(state.copyWith(collections: list));
    await _run(
      () => _repository.reorder(
        ReorderCollectionsRequest([for (final c in list) c.id]),
      ),
    );
  }

  Future<void> _run(Future<ApiResult<Object?>> Function() action) async {
    final result = await action();
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) {
        _logger.warning(failure.message);
        emit(state.copyWith(failedId: state.failedId + 1));
      },
    );
    await _reload();
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
