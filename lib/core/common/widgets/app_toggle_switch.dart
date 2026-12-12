import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Shared pill toggle switch (Figma: "Toggle" component, e.g. the
/// Settings notifications row). Pure UI — value/callback come in as
/// parameters, direction-aware via [AlignmentDirectional] so the thumb sits on
/// the correct side under RTL.
class AppToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const AppToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 29,
        height: 16,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? context.colors.primary : context.colors.divider,
          borderRadius: BorderRadius.circular(99),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 150),
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: context.colors.onPrimary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
