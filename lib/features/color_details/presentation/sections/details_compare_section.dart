import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/common/widgets/titled_group_widget.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/color_details/presentation/cubit/color_details_cubit.dart';
import 'package:pic_color/features/color_details/presentation/widgets/compare_result_widget.dart';
import 'package:pic_color/features/color_details/presentation/widgets/swatch_strip_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// Compare with a typed code or a saved color (F19).
class DetailsCompareSection extends StatelessWidget {
  const DetailsCompareSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ColorDetailsCubit>();
    return BlocBuilder<ColorDetailsCubit, ColorDetailsState>(
      buildWhen: (previous, current) =>
          previous.compare != current.compare ||
          previous.compareInvalid != current.compareInvalid ||
          previous.choices != current.choices,
      builder: (context, state) => TitledGroupWidget(
        title: context.tr.detailsCompare,
        children: [
          const SizedBox(height: 10),
          TextField(
            textDirection: TextDirection.ltr,
            autocorrect: false,
            maxLength: 9,
            style: context.textStyles.body,
            decoration: InputDecoration(
              hintText: '#RRGGBB',
              hintTextDirection: TextDirection.ltr,
              helperText: context.tr.detailsCompareHint,
              errorText: state.compareInvalid
                  ? context.tr.detailsCompareInvalid
                  : null,
              counterText: '',
              prefixIcon: const Icon(Icons.tag_rounded),
            ),
            onChanged: cubit.compareHex,
          ),
          if (state.choices.isNotEmpty) ...[
            const SizedBox(height: 12),
            SwatchStripWidget(
              colors: state.choices.take(8).toList(),
              onTap: cubit.compareWith,
              marked: state.compare == null
                  ? null
                  : state.choices.take(8).toList().indexOf(state.compare!),
              height: 36,
            ),
          ],
          if (state.compare != null) ...[
            const SizedBox(height: 14),
            CompareResultWidget(
              first: state.color,
              second: state.compare!,
              delta: context.tr.detailsDeltaE(state.deltaLabel!),
              verdict: state.matchKey!.tr(context),
            ),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
