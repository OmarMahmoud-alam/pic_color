import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// A small icon + text line: the capture note and the privacy statement.
class PermissionsNoteWidget extends StatelessWidget {
  const PermissionsNoteWidget({
    super.key,
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: context.colors.textSecondary),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: context.textStyles.hint)),
      ],
    );
  }
}
