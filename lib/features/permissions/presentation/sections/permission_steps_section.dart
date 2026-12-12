import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/common/widgets/app_placeholder_kind.dart';
import 'package:pic_color/core/common/widgets/app_placeholder_widget.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:pic_color/features/permissions/presentation/widgets/permission_step_card_widget.dart';
import 'package:pic_color/features/permissions/presentation/widgets/permissions_loading_widget.dart';
import 'package:pic_color/features/permissions/presentation/widgets/permissions_note_widget.dart';
import 'package:pic_color/translate/translate.dart';

class PermissionStepsSection extends StatelessWidget {
  const PermissionStepsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PermissionsCubit, PermissionsState>(
      buildWhen: (previous, current) =>
          previous.loadStatus != current.loadStatus ||
          previous.steps != current.steps ||
          previous.onlyMissing != current.onlyMissing,
      builder: (context, state) {
        final cubit = context.read<PermissionsCubit>();
        return switch (state.loadStatus) {
          RequestStatus.initial ||
          RequestStatus.loading => const PermissionsLoadingWidget(),
          RequestStatus.failure => AppPlaceholderWidget(
            kind: AppPlaceholderKind.failure,
            compact: true,
            title: context.tr.permissionsLoadFailed,
            actionLabel: context.tr.commonRetry,
            onAction: cubit.load,
          ),
          RequestStatus.success => Column(
            children: [
              for (final step in state.visibleSteps) ...[
                PermissionStepCardWidget(
                  step: step,
                  onAllow: () => cubit.allow(step.kind),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),
              PermissionsNoteWidget(
                icon: Icons.smartphone_rounded,
                text: context.tr.permissionsCaptureNote,
              ),
            ],
          ),
        };
      },
    );
  }
}
