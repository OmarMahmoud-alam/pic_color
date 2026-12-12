/// Pagination kit — every list that loads pages uses this, never a hand-rolled
/// scroll listener.
///
/// Data layer:   `PagedResponse<T>.fromJson(json, Item.fromJson)`, `PagedRequest`
/// Cubit state:  `AppPagingState<T>` + `.loading() / .appendPage() / .failed() / .reset()`
/// UI:           `AppPagedListView` / `AppPagedGridView` / `AppPagedSliverList`
library;

export 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart'
    show PagingState, PagingStateExtension, IntPagingStateExtension;

export 'app_paged_indicators.dart';
export 'app_paged_list.dart';
export 'paged_response.dart';
export 'paging_state_x.dart';
