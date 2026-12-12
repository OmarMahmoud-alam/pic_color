import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';
import 'package:pic_color/features/inspector/presentation/widgets/mode_bar_widget.dart';

class ModeBarSection extends StatelessWidget {
  const ModeBarSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InspectorCubit>();
    return BlocBuilder<InspectorCubit, InspectorState>(
      buildWhen: (previous, current) => previous.mode != current.mode,
      builder: (context, state) => ModeBarWidget(
        active: state.mode,
        onSelected: (mode) => unawaited(cubit.setMode(mode)),
      ),
    );
  }
}
