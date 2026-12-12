class CollectionsRequest {
  const CollectionsRequest({this.previewSize = 6});

  final int previewSize;
}

class CreateCollectionRequest {
  const CreateCollectionRequest(this.name);

  final String name;
}

class RenameCollectionRequest {
  const RenameCollectionRequest(this.id, this.name);

  final int id;
  final String name;
}

class DeleteCollectionRequest {
  const DeleteCollectionRequest(this.id);

  final int id;
}

/// Every collection id, in the new order (F17: drag to sort).
class ReorderCollectionsRequest {
  const ReorderCollectionsRequest(this.ids);

  final List<int> ids;
}

class CollectionColorsRequest {
  const CollectionColorsRequest(this.id);

  final int id;
}

class CollectionsOfColorRequest {
  const CollectionsOfColorRequest(this.colorId);

  final int colorId;
}

/// The color ends up in exactly [collectionIds].
class SetColorCollectionsRequest {
  const SetColorCollectionsRequest(this.colorId, this.collectionIds);

  final int colorId;
  final Set<int> collectionIds;
}

class RemoveFromCollectionRequest {
  const RemoveFromCollectionRequest(this.collectionId, this.colorId);

  final int collectionId;
  final int colorId;
}
