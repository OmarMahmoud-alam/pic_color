import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/library/presentation/cubit/library_cubit.dart';
import 'package:pic_color/translate/translate.dart';

/// Shows each [LibraryNotice] once, with "Undo" after a delete.
class LibraryListenerSection extends StatelessWidget {
  const LibraryListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<LibraryCubit, LibraryState>(
      listenWhen: (previous, current) => previous.noticeId != current.noticeId,
      listener: (context, state) {
        final key = state.noticeKey;
        if (key == null) return;
        final cubit = context.read<LibraryCubit>();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: context.colors.surfaceMuted,
              content: Text(key.tr(context), style: context.textStyles.body),
              action: state.canUndo
                  ? SnackBarAction(
                      label: context.tr.libraryUndo,
                      textColor: context.colors.primary,
                      onPressed: () => unawaited(cubit.undoDelete()),
                    )
                  : null,
            ),
          );
      },
      child: child,
    );
  }
}
