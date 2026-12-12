import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/common/widgets/app_primary_button.dart';
import 'package:pic_color/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:pic_color/features/permissions/presentation/widgets/permissions_hint_widget.dart';
import 'package:pic_color/features/permissions/presentation/widgets/permissions_note_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// Privacy line, the Start button (enabled only when `canStart`) and the
/// hint under it.
class PermissionsStartSection extends StatelessWidget {
  const PermissionsStartSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PermissionsCubit, PermissionsState>(
      buildWhen: (previous, current) =>
          previous.canStart != current.canStart ||
          previous.startStatus != current.startStatus,
      builder: (context, state) {
        final hintKey = state.startHintKey;
        return Column(
          children: [
            PermissionsNoteWidget(
              icon: Icons.shield_outlined,
              text: context.tr.permissionsPrivacy,
            ),
            const SizedBox(height: 20),
            AppPrimaryButton(
              label: context.tr.permissionsStart,
              height: 56,
              loading: state.startStatus.isLoading,
              onPressed: state.canStart
                  ? context.read<PermissionsCubit>().start
                  : null,
            ),
            if (hintKey != null)
              PermissionsHintWidget(
                text: hintKey.tr(context),
                isError: state.startStatus.isFailure,
              ),
          ],
        );
      },
    );
  }
}
