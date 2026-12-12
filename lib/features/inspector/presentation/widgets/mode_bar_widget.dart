import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';
import 'package:pic_color/features/inspector/presentation/widgets/mode_item_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// The mode bar (FigCraft ModeBar).
class ModeBarWidget extends StatelessWidget {
  const ModeBarWidget({
    super.key,
    required this.active,
    required this.onSelected,
  });

  final InspectorMode active;
  final ValueChanged<InspectorMode> onSelected;

  (IconData, String) _look(BuildContext context, InspectorMode mode) =>
      switch (mode) {
        InspectorMode.picker => (
          Icons.colorize_rounded,
          context.tr.inspectorModePicker,
        ),
        InspectorMode.palette => (
          Icons.palette_outlined,
          context.tr.inspectorModePalette,
        ),
        InspectorMode.pins => (
          Icons.push_pin_outlined,
          context.tr.inspectorModePins,
        ),
        InspectorMode.tools => (
          Icons.straighten_rounded,
          context.tr.inspectorModeTools,
        ),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.border),
      ),
      child: Row(
        children: [
          for (final mode in InspectorMode.values)
            ModeItemWidget(
              icon: _look(context, mode).$1,
              label: _look(context, mode).$2,
              active: mode == active,
              onTap: () => onSelected(mode),
            ),
        ],
      ),
    );
  }
}
