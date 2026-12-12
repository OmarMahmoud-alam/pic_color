import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/export/presentation/cubit/export_cubit.dart';
import 'package:pic_color/translate/translate.dart';

class ExportListenerSection extends StatelessWidget {
  const ExportListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ExportCubit, ExportState>(
      listenWhen: (previous, current) => previous.noticeId != current.noticeId,
      listener: (context, state) {
        final key = state.noticeKey;
        if (key == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              duration: const Duration(milliseconds: 1500),
              backgroundColor: context.colors.surfaceMuted,
              content: Text(key.tr(context), style: context.textStyles.body),
            ),
          );
      },
      child: child,
    );
  }
}
