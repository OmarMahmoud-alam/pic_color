import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/widgets/titled_group_widget.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/color_details/presentation/cubit/color_details_cubit.dart';
import 'package:pic_color/features/color_details/presentation/widgets/copy_row_widget.dart';
import 'package:pic_color/features/color_details/presentation/widgets/details_hero_widget.dart';
import 'package:pic_color/features/color_details/presentation/widgets/swatch_strip_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// The color, its formats, names and nearest references, shades and
/// harmonies (F18).
class DetailsOverviewSection extends StatelessWidget {
  const DetailsOverviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ColorDetailsCubit>();
    void copy(String text) => unawaited(cubit.copy(text));
    void copyColor(ArgbColor color) => copy(cubit.state.valueOf(color));
    return BlocBuilder<ColorDetailsCubit, ColorDetailsState>(
      buildWhen: (previous, current) =>
          previous.details != current.details ||
          previous.format != current.format,
      builder: (context, state) {
        final details = state.details!;
        final hue = state.hueKey.tr(context);
        final tone = state.toneKey?.tr(context);
        final name = tone == null
            ? hue
            : context.tr.detailsDescribed(hue, tone);
        String delta(double d) =>
            context.tr.detailsDeltaE(d.toStringAsFixed(1));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DetailsHeroWidget(
              color: state.color,
              title: name,
              code: state.valueOf(state.color),
              onCopy: () => copyColor(state.color),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 10, 4, 20),
              child: Text(
                context.tr.detailsTapToCopy,
                style: context.textStyles.hint,
              ),
            ),
            TitledGroupWidget(
              title: context.tr.detailsFormats,
              children: [
                for (final (label, value) in state.formats)
                  CopyRowWidget(
                    label: label,
                    value: value,
                    onCopy: () => copy(value),
                  ),
              ],
            ),
            TitledGroupWidget(
              title: context.tr.detailsNames,
              children: [
                CopyRowWidget(
                  label: context.tr.detailsCssName,
                  value: details.css.name,
                  swatch: details.css.color,
                  note: delta(details.distanceTo(details.css)),
                  onCopy: () => copy(details.css.name),
                ),
                CopyRowWidget(
                  label: context.tr.detailsMaterial,
                  value: details.material.name,
                  swatch: details.material.color,
                  note: delta(details.distanceTo(details.material)),
                  onCopy: () => copy(details.material.name),
                ),
                CopyRowWidget(
                  label: context.tr.detailsTailwind,
                  value: details.tailwind.name,
                  swatch: details.tailwind.color,
                  note: delta(details.distanceTo(details.tailwind)),
                  onCopy: () => copy(details.tailwind.name),
                ),
              ],
            ),
            TitledGroupWidget(
              title: context.tr.detailsShades,
              children: [
                const SizedBox(height: 10),
                SwatchStripWidget(
                  colors: details.shades,
                  marked: details.shadeIndex,
                  onTap: copyColor,
                ),
                const SizedBox(height: 10),
              ],
            ),
            TitledGroupWidget(
              title: context.tr.detailsHarmonies,
              children: [
                for (final (label, colors) in [
                  (
                    context.tr.detailsComplementary,
                    [state.color, details.complementary],
                  ),
                  (
                    context.tr.detailsTriadic,
                    [state.color, ...details.triadic],
                  ),
                  (
                    context.tr.detailsAnalogous,
                    [
                      details.analogous.first,
                      state.color,
                      details.analogous.last,
                    ],
                  ),
                ]) ...[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: 10,
                      bottom: 6,
                    ),
                    child: Text(label, style: context.textStyles.hint),
                  ),
                  SwatchStripWidget(
                    colors: colors,
                    onTap: copyColor,
                    height: 36,
                  ),
                ],
                const SizedBox(height: 10),
              ],
            ),
          ],
        );
      },
    );
  }
}
