import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/inspector/presentation/cubit/highlight_cubit.dart';

/// The dimming layer over the frozen frame; it ignores touches.
class HighlightMaskSection extends StatelessWidget {
  const HighlightMaskSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HighlightCubit, HighlightState>(
      buildWhen: (previous, current) => previous.image != current.image,
      builder: (context, state) {
        final image = state.image;
        if (image == null) return const SizedBox.shrink();
        return IgnorePointer(
          child: RawImage(
            image: image,
            fit: BoxFit.fill,
            // Blocky cells beat a blurred edge between lit and dim.
            filterQuality: FilterQuality.none,
          ),
        );
      },
    );
  }
}
