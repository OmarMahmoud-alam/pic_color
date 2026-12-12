part of 'collections_cubit.dart';

class CollectionsState {
  final RequestStatus status;
  final List<ColorCollection> collections;

  /// Changes on each failed action, for a SnackBar.
  final int failedId;

  const CollectionsState({
    this.status = RequestStatus.loading,
    this.collections = const [],
    this.failedId = 0,
  });

  bool get isEmpty => status == RequestStatus.success && collections.isEmpty;

  String get failedKey => LocaleKeys.collectionsFailed;

  CollectionsState copyWith({
    RequestStatus? status,
    List<ColorCollection>? collections,
    int? failedId,
  }) {
    return CollectionsState(
      status: status ?? this.status,
      collections: collections ?? this.collections,
      failedId: failedId ?? this.failedId,
    );
  }
}
