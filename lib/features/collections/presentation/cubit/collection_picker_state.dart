part of 'collection_picker_cubit.dart';

class CollectionPickerState {
  final int colorId;
  final RequestStatus status;
  final List<ColorCollection> collections;
  final Set<int> selected;

  /// Saved: the screen closes.
  final bool saved;

  const CollectionPickerState({
    required this.colorId,
    this.status = RequestStatus.loading,
    this.collections = const [],
    this.selected = const {},
    this.saved = false,
  });

  bool isSelected(ColorCollection collection) =>
      selected.contains(collection.id);

  CollectionPickerState copyWith({
    RequestStatus? status,
    List<ColorCollection>? collections,
    Set<int>? selected,
    bool? saved,
  }) {
    return CollectionPickerState(
      colorId: colorId,
      status: status ?? this.status,
      collections: collections ?? this.collections,
      selected: selected ?? this.selected,
      saved: saved ?? this.saved,
    );
  }
}
