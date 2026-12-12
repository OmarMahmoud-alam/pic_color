import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/collections/presentation/cubit/collections_cubit.dart';
import 'package:pic_color/translate/translate.dart';

class CollectionsListenerSection extends StatelessWidget {
  const CollectionsListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<CollectionsCubit, CollectionsState>(
      listenWhen: (previous, current) => previous.failedId != current.failedId,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: context.colors.surfaceMuted,
            content: Text(
              state.failedKey.tr(context),
              style: context.textStyles.body,
            ),
          ),
        ),
      child: child,
    );
  }
}
