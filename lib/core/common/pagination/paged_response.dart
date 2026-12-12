/// One page of a paginated list, read from the local database.
class PagedResponse<T> {
  const PagedResponse({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    this.total,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int? total;

  bool get hasMore => currentPage < lastPage;

  int get nextPage => currentPage + 1;

  /// A bare list: one page, no more.
  factory PagedResponse.single(List<T> items) =>
      PagedResponse(items: items, currentPage: 1, lastPage: 1);
}
