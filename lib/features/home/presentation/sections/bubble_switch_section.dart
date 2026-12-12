import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/home/presentation/cubit/home_cubit.dart';
import 'package:pic_color/features/home/presentation/widgets/bubble_switch_card_widget.dart';
import 'package:pic_color/translate/translate.dart';

class BubbleSwitchSection extends StatelessWidget {
  const BubbleSwitchSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) =>
          previous.bubble != current.bubble ||
          previous.toggleStatus != current.toggleStatus,
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        return BubbleSwitchCardWidget(
          title: state.titleKey.tr(context),
          subtitle: context.tr.homeBubbleHint,
          value: state.isOn,
          onChanged: (_) => cubit.toggle(),
          chipLabel: state.chipKey?.tr(context),
          warning: state.warningKey?.tr(context),
        );
      },
    );
  }
}
