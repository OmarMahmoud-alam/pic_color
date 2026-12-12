import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Round graphite button floating over the frozen frame.
class InspectorIconButtonWidget extends StatelessWidget {
  const InspectorIconButtonWidget({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surface.withValues(alpha: 0.92),
      shape: CircleBorder(side: BorderSide(color: context.colors.border)),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: context.colors.textPrimary, size: 22),
      ),
    );
  }
}
