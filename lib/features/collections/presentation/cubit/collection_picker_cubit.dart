import 'package:logging/logging.dart';

import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/features/collections/domain/repositories/collections_repository.dart';

part 'collection_picker_state.dart';

/// Puts one saved color in any number of collections (F17).
class CollectionPickerCubit extends SafeCubit<CollectionPickerState> {
  CollectionPickerCubit(this._repository, int colorId)
    : super(CollectionPickerState(colorId: colorId));

  static final Logger _logger = Logger('CollectionPickerCubit');

  final CollectionsRepository _repository;

  Future<void> load() async {
    final list = await _repository.collections(const CollectionsRequest());
    final selected = await _repository.collectionsOf(
      CollectionsOfColorRequest(state.colorId),
    );
    list.fold(
      onSuccess: (list) => selected.fold(
        onSuccess: (selected) => emit(
          state.copyWith(
            status: RequestStatus.success,
            collections: list,
            selected: selected,
          ),
        ),
        onFailure: (failure) => _fail(failure.message),
      ),
      onFailure: (failure) => _fail(failure.message),
    );
  }

  void _fail(String message) {
    _logger.warning(message);
    emit(state.copyWith(status: RequestStatus.failure));
  }

  void toggle(ColorCollection collection) {
    final selected = {...state.selected};
    if (!selected.remove(collection.id)) selected.add(collection.id);
    emit(state.copyWith(selected: selected));
  }

  /// A new collection starts ticked.
  Future<void> create(String name) async {
    final result = await _repository.create(CreateCollectionRequest(name));
    result.fold(
      onSuccess: (created) {
        if (created == null) return;
        emit(
          state.copyWith(
            collections: [...state.collections, created],
            selected: {...state.selected, created.id},
          ),
        );
      },
      onFailure: (failure) => _fail(failure.message),
    );
  }

  Future<void> save() async {
    final result = await _repository.setCollectionsOf(
      SetColorCollectionsRequest(state.colorId, state.selected),
    );
    result.fold(
      onSuccess: (_) => emit(state.copyWith(saved: true)),
      onFailure: (failure) => _fail(failure.message),
    );
  }
}
