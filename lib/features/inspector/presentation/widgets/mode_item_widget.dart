import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// One entry of the mode bar (FigCraft ModeItem).
class ModeItemWidget extends StatelessWidget {
  const ModeItemWidget({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final tone = active ? context.colors.textPrimary : context.colors.textHint;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: tone),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: context.textStyles.hint.copyWith(
                    fontSize: 11,
                    color: tone,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
