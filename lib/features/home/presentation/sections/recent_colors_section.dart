import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/common/source_name_x.dart';
import 'package:pic_color/core/common/widgets/color_row_widget.dart';
import 'package:pic_color/core/common/widgets/favorite_star_widget.dart';
import 'package:pic_color/core/utils/date_time_x.dart';
import 'package:pic_color/features/home/presentation/cubit/recent_colors_cubit.dart';
import 'package:pic_color/features/home/presentation/widgets/recent_colors_empty_widget.dart';
import 'package:pic_color/features/home/presentation/widgets/recent_colors_header_widget.dart';
import 'package:pic_color/features/library/router/library_names.dart';
import 'package:pic_color/translate/translate.dart';

/// "آخر الألوان": the last four saved colors, or how to save one.
class RecentColorsSection extends StatelessWidget {
  const RecentColorsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RecentColorsCubit>();
    return BlocBuilder<RecentColorsCubit, RecentColorsState>(
      buildWhen: (previous, current) =>
          previous.colors != current.colors ||
          previous.status != current.status,
      builder: (context, state) {
        if (state.colors.isEmpty) {
          return RecentColorsEmptyWidget(
            title: context.tr.homeRecentTitle,
            message: context.tr.homeRecentEmpty,
          );
        }
        return Column(
          children: [
            RecentColorsHeaderWidget(
              onViewAll: () => context.go(LibraryRouterNames.path),
            ),
            const SizedBox(height: 8),
            for (final color in state.colors) ...[
              ColorRowWidget(
                color: color.color,
                title: state.valueOf(color),
                subtitle:
                    '${context.sourceName(package: color.sourcePackage, label: color.sourceLabel)}${context.tr.commonListSeparator}'
                    '${color.createdAt.relativeLabel(context)}',
                trailing: FavoriteStarWidget(
                  isFavorite: color.isFavorite,
                  tooltip: color.isFavorite
                      ? context.tr.libraryUnfavorite
                      : context.tr.libraryFavorite,
                  onPressed: () => unawaited(cubit.toggleFavorite(color)),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}
