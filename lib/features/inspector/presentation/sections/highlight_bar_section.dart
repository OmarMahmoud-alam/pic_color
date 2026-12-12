import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/inspector/presentation/cubit/highlight_cubit.dart';
import 'package:pic_color/features/inspector/presentation/widgets/highlight_bar_widget.dart';

class HighlightBarSection extends StatelessWidget {
  const HighlightBarSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HighlightCubit>();
    return BlocBuilder<HighlightCubit, HighlightState>(
      buildWhen: (previous, current) =>
          previous.target != current.target ||
          previous.threshold != current.threshold ||
          previous.status != current.status ||
          previous.litShare != current.litShare,
      builder: (context, state) {
        if (!state.isActive) return const SizedBox.shrink();
        return HighlightBarWidget(
          state: state,
          onThreshold: (value) => unawaited(cubit.setThreshold(value)),
          onClose: cubit.clear,
        );
      },
    );
  }
}
