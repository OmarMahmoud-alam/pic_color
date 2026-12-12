import 'package:flutter/material.dart';

import 'package:pic_color/core/common/widgets/app_toggle_switch.dart';
import 'package:pic_color/core/theme/theme.dart';

/// Icon, title, hint and a switch.
class SettingsToggleRowWidget extends StatelessWidget {
  const SettingsToggleRowWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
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
                    Text(title, style: context.textStyles.label),
                    Text(hint, style: context.textStyles.hint),
                  ],
                ),
              ),
              AppToggleSwitch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
