import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Shared white, rounded, softly-shadowed card shell (Figma "Card" component,
/// reused across every stacked-card screen, e.g. Provider Profile). Pure UI —
/// takes only its content and optional padding override as parameters.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppCard({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border(bottom: BorderSide(color: context.colors.border)),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow.withValues(alpha: 0.12),
            blurRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}
