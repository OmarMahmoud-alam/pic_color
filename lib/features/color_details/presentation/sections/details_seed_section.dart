import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/common/widgets/titled_group_widget.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/color_details/presentation/cubit/color_details_cubit.dart';
import 'package:pic_color/features/color_details/presentation/widgets/seed_preview_widget.dart';
import 'package:pic_color/features/color_details/presentation/widgets/swatch_strip_widget.dart';
import 'package:pic_color/features/export/router/export_names.dart';
import 'package:pic_color/translate/translate.dart';

/// A Material 3 scheme from this color, light or dark (F20).
class DetailsSeedSection extends StatelessWidget {
  const DetailsSeedSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ColorDetailsCubit>();
    return BlocBuilder<ColorDetailsCubit, ColorDetailsState>(
      buildWhen: (previous, current) =>
          previous.seedDark != current.seedDark ||
          previous.details != current.details,
      builder: (context, state) {
        final seed = state.details!.seed;
        return TitledGroupWidget(
          title: context.tr.detailsSeed,
          children: [
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(context.tr.detailsSeedLight),
                  icon: const Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(context.tr.detailsSeedDark),
                  icon: const Icon(Icons.dark_mode_outlined),
                ),
              ],
              selected: {state.seedDark},
              onSelectionChanged: (value) =>
                  cubit.setSeedDark(dark: value.first),
            ),
            const SizedBox(height: 12),
            SeedPreviewWidget(roles: state.seedRoles),
            for (final MapEntry(key: name, value: tones)
                in seed.palettes.entries) ...[
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 12, bottom: 6),
                child: Text(
                  name,
                  textDirection: TextDirection.ltr,
                  style: context.textStyles.hint,
                ),
              ),
              SwatchStripWidget(
                colors: tones,
                height: 28,
                onTap: (color) => unawaited(cubit.copy(state.valueOf(color))),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () =>
                  unawaited(context.push(ExportRouterNames.seed(state.color))),
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(context.tr.detailsSeedExport),
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}
