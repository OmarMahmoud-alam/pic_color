import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// One color with the name it gets in the file; when [roles] is given, a
/// tap opens a menu to change its role.
class ExportRoleRowWidget extends StatelessWidget {
  const ExportRoleRowWidget({
    super.key,
    required this.color,
    required this.name,
    required this.noRoleLabel,
    this.onRole,
  });

  final ArgbColor color;
  final String name;
  final String noRoleLabel;
  final ValueChanged<ThemeRole?>? onRole;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Color(color.value),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: context.colors.border),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                ColorFormatter.hex(color),
                textDirection: TextDirection.ltr,
                style: context.textStyles.body,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: context.colors.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              name,
              textDirection: TextDirection.ltr,
              style: context.textStyles.label,
            ),
          ),
          if (onRole != null)
            Icon(Icons.arrow_drop_down_rounded, color: context.colors.textHint),
        ],
      ),
    );
    if (onRole == null) return row;
    // A null value means "dismissed" to PopupMenuButton, so "no role" is
    // the index past the last role.
    const none = -1;
    return PopupMenuButton<int>(
      tooltip: name,
      onSelected: (index) =>
          onRole!(index == none ? null : ThemeRole.values[index]),
      itemBuilder: (_) => [
        for (final role in ThemeRole.values)
          PopupMenuItem(value: role.index, child: Text(role.name)),
        PopupMenuItem(value: none, child: Text(noRoleLabel)),
      ],
      child: row,
    );
  }
}
