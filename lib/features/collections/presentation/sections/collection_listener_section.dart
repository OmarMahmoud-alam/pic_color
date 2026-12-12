import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/collections/presentation/cubit/collection_cubit.dart';
import 'package:pic_color/translate/translate.dart';

/// Notices, and leaving once the collection is gone.
class CollectionListenerSection extends StatelessWidget {
  const CollectionListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CollectionCubit, CollectionState>(
          listenWhen: (previous, current) => !previous.gone && current.gone,
          listener: (context, _) {
            if (context.canPop()) context.pop();
          },
        ),
        BlocListener<CollectionCubit, CollectionState>(
          listenWhen: (previous, current) =>
              previous.noticeId != current.noticeId,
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
                  content: Text(
                    key.tr(context),
                    style: context.textStyles.body,
                  ),
                ),
              );
          },
        ),
      ],
      child: child,
    );
  }
}
