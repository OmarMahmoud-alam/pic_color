import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/color_details/presentation/cubit/color_details_cubit.dart';
import 'package:pic_color/features/color_details/presentation/sections/color_details_listener_section.dart';
import 'package:pic_color/features/color_details/presentation/sections/details_compare_section.dart';
import 'package:pic_color/features/color_details/presentation/sections/details_overview_section.dart';
import 'package:pic_color/features/color_details/presentation/sections/details_seed_section.dart';
import 'package:pic_color/translate/translate.dart';

/// One color in depth (F18–F20).
class ColorDetailsView extends StatelessWidget {
  const ColorDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ColorDetailsListenerSection(
      child: Scaffold(
        appBar: AppBar(title: Text(context.tr.detailsTitle)),
        body: BlocBuilder<ColorDetailsCubit, ColorDetailsState>(
          buildWhen: (previous, current) =>
              (previous.details == null) != (current.details == null) ||
              previous.failed != current.failed,
          builder: (context, state) {
            if (state.details == null) {
              return Center(
                child: state.failed
                    ? Text(
                        context.tr.commonErrorTitle,
                        style: context.textStyles.body,
                      )
                    : const CircularProgressIndicator(),
              );
            }
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 32),
              children: const [
                DetailsOverviewSection(),
                DetailsCompareSection(),
                DetailsSeedSection(),
              ],
            );
          },
        ),
      ),
    );
  }
}
