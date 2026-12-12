import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/collections/data/models/requests/collection_screen_requests.dart';

abstract class CollectionsRepository {
  /// Collections or library rows changed (here or in the overlay).
  Stream<void> get changes;

  Future<ApiResult<List<ColorCollection>>> collections(
    CollectionsRequest request,
  );

  Future<ApiResult<ColorCollection?>> collection(
    CollectionColorsRequest request,
  );

  Future<ApiResult<ColorCollection?>> create(CreateCollectionRequest request);

  Future<ApiResult<void>> rename(RenameCollectionRequest request);

  Future<ApiResult<void>> delete(DeleteCollectionRequest request);

  Future<ApiResult<void>> reorder(ReorderCollectionsRequest request);

  Future<ApiResult<List<SavedColor>>> colors(CollectionColorsRequest request);

  Future<ApiResult<Set<int>>> collectionsOf(CollectionsOfColorRequest request);

  Future<ApiResult<void>> setCollectionsOf(SetColorCollectionsRequest request);

  Future<ApiResult<void>> remove(RemoveFromCollectionRequest request);

  Future<ApiResult<ColorFormat>> format(ReadCollectionsFormatRequest request);

  Future<ApiResult<void>> copy(CopyCollectionColorRequest request);
}
