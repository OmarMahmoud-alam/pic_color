import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/widgets/palette_strip_widget.dart';
import 'package:pic_color/core/common/widgets/titled_group_widget.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/export/presentation/cubit/export_cubit.dart';
import 'package:pic_color/features/export/presentation/widgets/export_preview_widget.dart';
import 'package:pic_color/features/export/presentation/widgets/export_role_row_widget.dart';
import 'package:pic_color/translate/translate.dart';

class ExportBodySection extends StatelessWidget {
  const ExportBodySection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ExportCubit>();
    return BlocBuilder<ExportCubit, ExportState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.source != current.source ||
          previous.target != current.target ||
          previous.dark != current.dark,
      builder: (context, state) {
        switch (state.status) {
          case ExportStatus.loading:
            return const Center(child: CircularProgressIndicator());
          case ExportStatus.missing:
            return Center(
              child: Text(
                context.tr.exportMissing,
                style: context.textStyles.body,
              ),
            );
          case ExportStatus.ready:
        }
        final palette = state.palette!;
        final text = state.text;
        return ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
          children: [
            Text(
              // The code is isolated so "#" stays on its left in Arabic.
              state.isSeed
                  ? context.tr.exportSeedName('\u2066${palette.name}\u2069')
                  : palette.name,
              style: context.textStyles.title,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(context.tr.exportMood, style: context.textStyles.hint),
                for (final key in state.moodKeys)
                  Chip(
                    label: Text(key.tr(context)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            if (state.canMakeDark)
              SwitchListTile(
                contentPadding: EdgeInsetsDirectional.zero,
                title: Text(context.tr.exportDark),
                subtitle: Text(
                  context.tr.exportDarkHint,
                  style: context.textStyles.hint,
                ),
                value: state.dark,
                onChanged: (dark) => cubit.setDark(dark: dark),
              ),
            const SizedBox(height: 8),
            TitledGroupWidget(
              title: state.canEditRoles
                  ? '${context.tr.exportRoles} · ${context.tr.exportRolesHint}'
                  : context.tr.exportRoles,
              children: [
                for (var i = 0; i < palette.entries.length; i++)
                  ExportRoleRowWidget(
                    color: palette.entries[i].color,
                    name: state.names[i],
                    noRoleLabel: context.tr.exportNoRole,
                    onRole: state.canEditRoles
                        ? (role) => cubit.assign(i, role)
                        : null,
                  ),
              ],
            ),
            TitledGroupWidget(
              title: context.tr.exportFormat,
              children: [
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final target in ExportTarget.all)
                      ChoiceChip(
                        label: Text(switch (target.kind) {
                          ExportKind.text => target.format!.label,
                          ExportKind.ase => 'Adobe .ase',
                          ExportKind.image => context.tr.exportImage,
                        }),
                        selected: target == state.target,
                        onSelected: (_) => cubit.setTarget(target),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
            if (text != null)
              ExportPreviewWidget(text: text)
            else
              PaletteStripWidget(
                height: 120,
                swatches: [
                  for (final entry in palette.entries)
                    PaletteSwatch(color: entry.color, share: 1),
                ],
              ),
          ],
        );
      },
    );
  }
}
