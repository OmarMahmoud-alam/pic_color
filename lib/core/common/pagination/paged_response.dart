/// One page of a paginated list as returned by the API.
///
/// `fromJson` accepts the two shapes most backends use:
/// - Laravel-style: `{ "data": [...], "meta": { "current_page", "last_page", "total" } }`
/// - flat: `{ "items"|"data": [...], "current_page", "last_page", "total" }`
///
/// Pass [itemParser] so the model stays typed; adapt [fromJson] once here if
/// a backend uses other field names — no feature code changes.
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

  factory PagedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) itemParser,
  ) {
    final meta = json['meta'] as Map<String, dynamic>? ?? json;
    final rawItems = (json['data'] ?? json['items'] ?? const []) as List;
    return PagedResponse(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(itemParser)
          .toList(growable: false),
      currentPage: _int(meta['current_page'] ?? meta['currentPage'] ?? 1),
      lastPage: _int(meta['last_page'] ?? meta['lastPage'] ?? 1),
      total: meta['total'] == null ? null : _int(meta['total']),
    );
  }

  /// For endpoints that return a bare list: one page, no more.
  factory PagedResponse.single(List<T> items) =>
      PagedResponse(items: items, currentPage: 1, lastPage: 1);

  static int _int(Object? value) => switch (value) {
    int v => v,
    num v => v.toInt(),
    String v => int.tryParse(v) ?? 1,
    _ => 1,
  };
}

/// Mix into a Request class for a paginated endpoint so every list shares
/// the same query parameter names.
mixin PagedRequest {
  int get page;
  int get perPage => 20;

  Map<String, dynamic> get pagingJson => {'page': page, 'per_page': perPage};
}
