import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/skeleton_box.dart';
import 'package:pic_color/core/common/widgets/app_placeholder_kind.dart';
import 'package:pic_color/core/common/widgets/app_placeholder_widget.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Default first-page loading: a column of skeleton rows.
class AppPagedFirstPageLoading extends StatelessWidget {
  const AppPagedFirstPageLoading({
    super.key,
    this.rows = 6,
    this.rowHeight = 72,
  });

  final int rows;
  final double rowHeight;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rows,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => SkeletonBox(height: rowHeight, radius: 12),
    );
  }
}

/// Small spinner appended under the list while the next page loads.
class AppPagedNewPageLoading extends StatelessWidget {
  const AppPagedNewPageLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: 16),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      ),
    );
  }
}

/// First page failed: full placeholder with retry.
class AppPagedFirstPageError extends StatelessWidget {
  const AppPagedFirstPageError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderWidget(
      kind: AppPlaceholderKind.failure,
      title: context.tr.commonErrorTitle,
      message: (error?.toString() ?? LocaleKeys.errorsUnknown).tr(context),
      actionLabel: context.tr.commonRetry,
      onAction: onRetry,
    );
  }
}

/// A later page failed: compact row with retry under the loaded items.
class AppPagedNewPageError extends StatelessWidget {
  const AppPagedNewPageError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              (error?.toString() ?? LocaleKeys.errorsUnknown).tr(context),
              style: context.textStyles.hint.copyWith(
                color: context.colors.error,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(context.tr.commonRetry),
          ),
        ],
      ),
    );
  }
}

/// Nothing to show on a successful, empty first page.
class AppPagedEmpty extends StatelessWidget {
  const AppPagedEmpty({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.svgAsset,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final String? svgAsset;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderWidget(
      kind: AppPlaceholderKind.empty,
      title: title,
      message: message,
      icon: icon,
      svgAsset: svgAsset,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}
