import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/inspector/presentation/cubit/picker_cubit.dart';
import 'package:pic_color/features/inspector/presentation/widgets/picker_loupe_widget.dart';

class PickerLoupeSection extends StatelessWidget {
  const PickerLoupeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => BlocBuilder<PickerCubit, PickerState>(
        buildWhen: (previous, current) =>
            previous.grid != current.grid || previous.format != current.format,
        builder: (context, state) => PickerLoupeWidget(
          point: Offset(
            (state.x + 0.5) * constraints.maxWidth / state.frameWidth,
            (state.y + 0.5) * constraints.maxHeight / state.frameHeight,
          ),
          grid: state.grid,
          cells: PickerCubit.loupeCells,
          color: state.color,
          value: state.value,
        ),
      ),
    );
  }
}
