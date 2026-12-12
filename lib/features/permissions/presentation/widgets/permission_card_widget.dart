import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// One permission step (FigCraft 01): icon, title, reason, and either a
/// granted check or an "Allow" pill.
class PermissionCardWidget extends StatelessWidget {
  const PermissionCardWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.reason,
    required this.isGranted,
    required this.allowLabel,
    required this.grantedLabel,
    required this.onAllow,
  });

  final IconData icon;
  final String title;
  final String reason;
  final bool isGranted;
  final String allowLabel;
  final String grantedLabel;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: colors.textPrimary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.textStyles.sectionTitle),
                const SizedBox(height: 4),
                Text(reason, style: context.textStyles.hint),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: isGranted
                ? _GrantedBadge(key: const ValueKey(true), label: grantedLabel)
                : _AllowPill(
                    key: const ValueKey(false),
                    label: allowLabel,
                    onPressed: onAllow,
                  ),
          ),
        ],
      ),
    );
  }
}

class _GrantedBadge extends StatelessWidget {
  const _GrantedBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.colors.success.withValues(alpha: 0.16),
        ),
        child: Icon(
          Icons.check_rounded,
          size: 22,
          color: context.colors.success,
        ),
      ),
    );
  }
}

class _AllowPill extends StatelessWidget {
  const _AllowPill({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: context.colors.textPrimary,
        foregroundColor: context.colors.background,
        minimumSize: const Size(72, 40),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 18),
        shape: const StadiumBorder(),
        textStyle: context.textStyles.button,
      ),
      child: Text(label),
    );
  }
}
