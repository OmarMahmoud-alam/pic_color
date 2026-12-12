import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:pic_color/translate/translate.dart';

class SettingsListenerSection extends StatelessWidget {
  const SettingsListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) => previous.noticeId != current.noticeId,
      listener: (context, state) {
        final key = state.noticeKey;
        if (key == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: context.colors.surfaceMuted,
              content: Text(key.tr(context), style: context.textStyles.body),
            ),
          );
      },
      child: child,
    );
  }
}
