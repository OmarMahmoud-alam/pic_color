import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import 'paged_response.dart';

/// Page-number pagination state, ready to sit inside a feature's single
/// state class:
///
/// ```dart
/// class OrdersState {
///   final AppPagingState<OrderResponse> orders;
///   const OrdersState({this.orders = const AppPagingState()});
/// }
/// ```
typedef AppPagingState<T> = PagingState<int, T>;

/// Cubit-side helpers so a paginated feature never touches
/// `PagingController`. The cubit exposes exactly two methods, `fetchNextPage`
/// and `refresh`:
///
/// ```dart
/// Future<void> fetchNextPage() async {
///   final paging = state.orders;
///   if (paging.isLoading || !paging.hasNextPage) return;
///   emit(state.copyWith(orders: paging.loading()));
///   final result = await _getOrders(OrdersRequest(page: paging.nextIntPageKey));
///   result.fold(
///     onSuccess: (page) => emit(state.copyWith(orders: state.orders.appendPage(page))),
///     onFailure: (f) => emit(state.copyWith(orders: state.orders.failed(f.message))),
///   );
/// }
///
/// Future<void> refresh() {
///   emit(state.copyWith(orders: state.orders.reset()));
///   return fetchNextPage();
/// }
/// ```
extension AppPagingStateX<T> on PagingState<int, T> {
  /// Marks a page request in flight and clears the previous error.
  PagingState<int, T> loading() => copyWith(isLoading: true, error: null);

  /// Appends a fetched page and records whether another one exists.
  PagingState<int, T> appendPage(PagedResponse<T> page) => copyWith(
    pages: [...?pages, page.items],
    keys: [...?keys, page.currentPage],
    hasNextPage: page.hasMore,
    isLoading: false,
    error: null,
  );

  /// Records a failure. [error] is a translation key or server message —
  /// the list widgets translate it with `.tr(context)`.
  PagingState<int, T> failed(Object error) =>
      copyWith(isLoading: false, error: error);

  /// Replaces one item in place (e.g. after a status change).
  PagingState<int, T> updateWhere(
    bool Function(T item) test,
    T Function(T item) update,
  ) => mapItems((item) => test(item) ? update(item) : item);

  /// Drops matching items (e.g. after a delete).
  PagingState<int, T> removeWhere(bool Function(T item) test) =>
      filterItems((item) => !test(item));

  /// Adds an item at the top of the first page (e.g. a freshly created row).
  PagingState<int, T> prepend(T item) {
    final current = pages ?? const [];
    if (current.isEmpty) {
      return copyWith(
        pages: [
          [item],
        ],
        keys: [1],
      );
    }
    return copyWith(
      pages: [
        [item, ...current.first],
        ...current.skip(1),
      ],
    );
  }

  int get itemCount => items?.length ?? 0;
  bool get isEmpty => itemCount == 0;
  bool get isFirstLoad => (pages == null || pages!.isEmpty) && isLoading;
}
