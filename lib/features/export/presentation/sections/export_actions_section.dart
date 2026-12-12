import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/export/presentation/cubit/export_cubit.dart';
import 'package:pic_color/translate/translate.dart';

/// Copy (text only) and share, pinned under the body.
class ExportActionsSection extends StatelessWidget {
  const ExportActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ExportCubit>();
    return BlocBuilder<ExportCubit, ExportState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.target != current.target,
      builder: (context, state) {
        if (state.status != ExportStatus.ready) return const SizedBox.shrink();
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12),
            child: Row(
              children: [
                if (state.target.isText) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => unawaited(cubit.copy()),
                      icon: const Icon(Icons.copy_rounded),
                      label: Text(context.tr.exportCopy),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => unawaited(cubit.share()),
                    icon: const Icon(Icons.ios_share_rounded),
                    label: Text(context.tr.exportShare),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
