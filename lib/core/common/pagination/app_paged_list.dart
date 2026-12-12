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
  String? emptySvgAsset,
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
      svgAsset: emptySvgAsset,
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
    this.emptySvgAsset,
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
  final String? emptySvgAsset;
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
        emptySvgAsset: emptySvgAsset,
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

/// Grid variant of [AppPagedListView].
class AppPagedGridView<T> extends StatelessWidget {
  const AppPagedGridView({
    super.key,
    required this.state,
    required this.fetchNextPage,
    required this.itemBuilder,
    required this.emptyTitle,
    required this.gridDelegate,
    this.onRefresh,
    this.emptyMessage,
    this.emptyIcon,
    this.padding = const EdgeInsetsDirectional.all(16),
    this.firstPageProgressIndicatorBuilder,
  });

  final PagingState<int, T> state;
  final VoidCallback fetchNextPage;
  final Future<void> Function()? onRefresh;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final String emptyTitle;
  final String? emptyMessage;
  final IconData? emptyIcon;
  final SliverGridDelegate gridDelegate;
  final EdgeInsetsGeometry padding;
  final WidgetBuilder? firstPageProgressIndicatorBuilder;

  @override
  Widget build(BuildContext context) {
    final grid = PagedGridView<int, T>(
      state: state,
      fetchNextPage: fetchNextPage,
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: gridDelegate,
      builderDelegate: appPagedDelegate<T>(
        itemBuilder: itemBuilder,
        onRetry: fetchNextPage,
        error: state.error,
        emptyTitle: emptyTitle,
        emptyMessage: emptyMessage,
        emptyIcon: emptyIcon,
        firstPageProgressIndicatorBuilder: firstPageProgressIndicatorBuilder,
      ),
    );
    if (onRefresh == null) return grid;
    return AppRefreshIndicator(onRefresh: onRefresh!, child: grid);
  }
}

/// Sliver variant for screens composed with `CustomScrollView` (a header
/// section above the list). The enclosing scroll view owns refresh.
class AppPagedSliverList<T> extends StatelessWidget {
  const AppPagedSliverList({
    super.key,
    required this.state,
    required this.fetchNextPage,
    required this.itemBuilder,
    required this.emptyTitle,
    this.emptyMessage,
    this.emptyIcon,
    this.separatorBuilder,
    this.firstPageProgressIndicatorBuilder,
  });

  final PagingState<int, T> state;
  final VoidCallback fetchNextPage;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final String emptyTitle;
  final String? emptyMessage;
  final IconData? emptyIcon;
  final IndexedWidgetBuilder? separatorBuilder;
  final WidgetBuilder? firstPageProgressIndicatorBuilder;

  @override
  Widget build(BuildContext context) {
    return PagedSliverList<int, T>.separated(
      state: state,
      fetchNextPage: fetchNextPage,
      separatorBuilder:
          separatorBuilder ?? (_, _) => const SizedBox(height: 12),
      builderDelegate: appPagedDelegate<T>(
        itemBuilder: itemBuilder,
        onRetry: fetchNextPage,
        error: state.error,
        emptyTitle: emptyTitle,
        emptyMessage: emptyMessage,
        emptyIcon: emptyIcon,
        firstPageProgressIndicatorBuilder: firstPageProgressIndicatorBuilder,
      ),
    );
  }
}
