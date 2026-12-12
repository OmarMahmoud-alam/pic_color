import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/common/widgets/app_placeholder_widget.dart';
import 'package:pic_color/core/common/widgets/color_row_widget.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/collections/presentation/cubit/collection_cubit.dart';
import 'package:pic_color/features/color_details/router/color_details_names.dart';
import 'package:pic_color/translate/translate.dart';

/// Tap copies, the arrow opens details, the minus takes the color out.
class CollectionColorsSection extends StatelessWidget {
  const CollectionColorsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionCubit>();
    return BlocBuilder<CollectionCubit, CollectionState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.colors != current.colors ||
          previous.format != current.format,
      builder: (context, state) {
        if (state.status == RequestStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.isEmpty) {
          return AppPlaceholderWidget(
            icon: Icons.palette_outlined,
            title: context.tr.collectionsColorsEmpty,
            message: context.tr.collectionsColorsEmptyHint,
          );
        }
        return ListView.separated(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 32),
          itemCount: state.colors.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final color = state.colors[index];
            return ColorRowWidget(
              color: color.color,
              title: state.valueOf(color),
              subtitle: color.sourceLabel ?? color.note,
              onTap: () => unawaited(cubit.copy(color)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: context.tr.collectionsRemove,
                    icon: Icon(
                      Icons.remove_circle_outline_rounded,
                      color: context.colors.textHint,
                    ),
                    onPressed: () => unawaited(cubit.remove(color)),
                  ),
                  IconButton(
                    tooltip: context.tr.detailsOpen,
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => unawaited(
                      context.push(
                        ColorDetailsRouterNames.location(color.color),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
