import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import 'package:pic_color/core/common/widgets/app_refresh_indicator.dart';
import 'app_paged_indicators.dart';

/// Builds the item and state indicators for every paged layout below.
/// Feature code passes only [itemBuilder] and the empty-state copy; all
/// loading / error / empty visuals are the shared core ones.
PagedChildBuilderDelegate<T> appPagedDelegate<T>({
  required Widget Function(BuildContext context, T item, int index) itemBuilder,
  required VoidCallback onRetry,
  required Object? error,
  required String emptyTitle,
  String? emptyMessage,
  IconData? emptyIcon,
  String? emptyActionLabel,
  VoidCallback? onEmptyAction,
  WidgetBuilder? firstPageProgressIndicatorBuilder,
  Widget? noMoreItemsIndicator,
  int invisibleItemsThreshold = 3,
}) {
  return PagedChildBuilderDelegate<T>(
    itemBuilder: itemBuilder,
    invisibleItemsThreshold: invisibleItemsThreshold,
    firstPageProgressIndicatorBuilder:
        firstPageProgressIndicatorBuilder ??
        (_) => const AppPagedFirstPageLoading(),
    newPageProgressIndicatorBuilder: (_) => const AppPagedNewPageLoading(),
    firstPageErrorIndicatorBuilder: (context) =>
        AppPagedFirstPageError(error: error, onRetry: onRetry),
    newPageErrorIndicatorBuilder: (context) =>
        AppPagedNewPageError(error: error, onRetry: onRetry),
    noItemsFoundIndicatorBuilder: (_) => AppPagedEmpty(
      title: emptyTitle,
      message: emptyMessage,
      icon: emptyIcon,
      actionLabel: emptyActionLabel,
      onAction: onEmptyAction,
    ),
    noMoreItemsIndicatorBuilder: noMoreItemsIndicator == null
        ? null
        : (_) => noMoreItemsIndicator,
  );
}

/// Infinite-scrolling list driven by a `PagingState` held in the cubit.
///
/// ```dart
/// BlocBuilder<OrdersCubit, OrdersState>(
///   buildWhen: (p, c) => p.orders != c.orders,
///   builder: (context, state) => AppPagedListView<OrderResponse>(
///     state: state.orders,
///     fetchNextPage: context.read<OrdersCubit>().fetchNextPage,
///     onRefresh: context.read<OrdersCubit>().refresh,
///     itemBuilder: (context, order, _) => OrderCard(order: order),
///     emptyTitle: context.tr.ordersEmptyTitle,
///   ),
/// )
/// ```
///
/// Pull-to-refresh is on when [onRefresh] is given. Separators default to a
/// 12px gap; pass [separatorBuilder] for a divider. Errors held in
/// `state.error` (a key or server text) are translated by the indicators.
class AppPagedListView<T> extends StatelessWidget {
  const AppPagedListView({
    super.key,
    required this.state,
    required this.fetchNextPage,
    required this.itemBuilder,
    required this.emptyTitle,
    this.onRefresh,
    this.emptyMessage,
    this.emptyIcon,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.padding = const EdgeInsetsDirectional.all(16),
    this.separatorBuilder,
    this.firstPageProgressIndicatorBuilder,
    this.noMoreItemsIndicator,
  });

  final PagingState<int, T> state;
  final VoidCallback fetchNextPage;
  final Future<void> Function()? onRefresh;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final String emptyTitle;
  final String? emptyMessage;
  final IconData? emptyIcon;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final EdgeInsetsGeometry padding;
  final IndexedWidgetBuilder? separatorBuilder;
  final WidgetBuilder? firstPageProgressIndicatorBuilder;
  final Widget? noMoreItemsIndicator;

  @override
  Widget build(BuildContext context) {
    final list = PagedListView<int, T>.separated(
      state: state,
      fetchNextPage: fetchNextPage,
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      separatorBuilder:
          separatorBuilder ?? (_, _) => const SizedBox(height: 12),
      builderDelegate: appPagedDelegate<T>(
        itemBuilder: itemBuilder,
        onRetry: fetchNextPage,
        error: state.error,
        emptyTitle: emptyTitle,
        emptyMessage: emptyMessage,
        emptyIcon: emptyIcon,
        emptyActionLabel: emptyActionLabel,
        onEmptyAction: onEmptyAction,
        firstPageProgressIndicatorBuilder: firstPageProgressIndicatorBuilder,
        noMoreItemsIndicator: noMoreItemsIndicator,
      ),
    );
    if (onRefresh == null) return list;
    return AppRefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}
