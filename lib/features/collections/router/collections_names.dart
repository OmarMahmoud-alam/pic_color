class CollectionsRouterNames {
  const CollectionsRouterNames._();

  static const String path = '/collections';

  static String collection(int id) => '$path/$id';

  /// Pick the collections of a saved color.
  static String assign(int colorId) => '$path/assign/$colorId';
}
