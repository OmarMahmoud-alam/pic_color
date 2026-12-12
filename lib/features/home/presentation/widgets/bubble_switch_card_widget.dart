import 'package:flutter/material.dart';

import 'package:pic_color/core/common/widgets/app_spectrum_mark.dart';
import 'package:pic_color/core/common/widgets/app_toggle_switch.dart';
import 'package:pic_color/core/theme/theme.dart';

/// The big on/off card on Home (FigCraft 02 Home).
class BubbleSwitchCardWidget extends StatelessWidget {
  const BubbleSwitchCardWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.chipLabel,
    this.warning,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// The green "ready" chip, shown while the bubble runs.
  final String? chipLabel;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(20),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppSpectrumMark(size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.textStyles.title),
                    const SizedBox(height: 4),
                    Text(subtitle, style: context.textStyles.hint),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppToggleSwitch(value: value, onChanged: onChanged),
            ],
          ),
          if (chipLabel != null) ...[
            const SizedBox(height: 16),
            _StatusChip(label: chipLabel!),
          ],
          if (warning != null) ...[
            const SizedBox(height: 12),
            Text(
              warning!,
              style: context.textStyles.hint.copyWith(
                color: context.colors.warning,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.success;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 8),
          Text(label, style: context.textStyles.label.copyWith(color: color)),
        ],
      ),
    );
  }
}
