import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/common/color_name_x.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';
import 'package:pic_color/features/inspector/presentation/cubit/picker_cubit.dart';

/// Touching or dragging anywhere on the frozen frame picks the pixel under
/// the finger.
class PickerTouchSection extends StatelessWidget {
  const PickerTouchSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PickerCubit>();
    return LayoutBuilder(
      builder: (context, constraints) {
        void pick(Offset point) => cubit.moveToView(
          point.dx,
          point.dy,
          constraints.maxWidth,
          constraints.maxHeight,
        );
        void speak() => unawaited(
          cubit.speak(
            SpeakColorRequest(
              text: context.colorName(cubit.state.color),
              languageCode: Localizations.localeOf(context).languageCode,
            ),
          ),
        );
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => pick(details.localPosition),
          onPanStart: (details) => pick(details.localPosition),
          onPanUpdate: (details) => pick(details.localPosition),
          onTapUp: (_) => speak(),
          onPanEnd: (_) => speak(),
        );
      },
    );
  }
}
