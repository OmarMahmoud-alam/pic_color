import 'collections_requests.dart';
import 'color_collection.dart';
import 'saved_color.dart';

/// Collections of saved colors (F17, docs/DATA.md §2).
abstract class CollectionsDataSource {
  Stream<void> get changes;

  /// In the user's order.
  Future<List<ColorCollection>> collections(CollectionsRequest request);

  Future<ColorCollection?> collection(CollectionColorsRequest request);

  /// Added last; a blank name is refused (returns null).
  Future<ColorCollection?> create(CreateCollectionRequest request);

  Future<void> rename(RenameCollectionRequest request);

  /// The colors stay in the library.
  Future<void> delete(DeleteCollectionRequest request);

  Future<void> reorder(ReorderCollectionsRequest request);

  /// Newest added first.
  Future<List<SavedColor>> colors(CollectionColorsRequest request);

  Future<Set<int>> collectionsOf(CollectionsOfColorRequest request);

  Future<void> setCollectionsOf(SetColorCollectionsRequest request);

  Future<void> remove(RemoveFromCollectionRequest request);
}
