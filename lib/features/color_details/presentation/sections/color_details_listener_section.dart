import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/color_details/presentation/cubit/color_details_cubit.dart';
import 'package:pic_color/translate/translate.dart';

class ColorDetailsListenerSection extends StatelessWidget {
  const ColorDetailsListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ColorDetailsCubit, ColorDetailsState>(
      listenWhen: (previous, current) => previous.copyId != current.copyId,
      listener: (context, state) {
        final copied = state.copied;
        if (copied == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              duration: const Duration(milliseconds: 1500),
              backgroundColor: context.colors.surfaceMuted,
              content: Text(
                context.tr.detailsCopied(copied),
                style: context.textStyles.body,
              ),
            ),
          );
      },
      child: child,
    );
  }
}
