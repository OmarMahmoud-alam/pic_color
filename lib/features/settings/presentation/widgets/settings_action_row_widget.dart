import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Icon, title and hint; the whole row is the button.
class SettingsActionRowWidget extends StatelessWidget {
  const SettingsActionRowWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final tone = danger ? context.colors.error : context.colors.textPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: context.colors.textPrimary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textStyles.label.copyWith(color: tone),
                  ),
                  Text(hint, style: context.textStyles.hint),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
