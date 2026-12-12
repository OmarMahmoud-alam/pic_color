import 'package:flutter/material.dart';

import 'package:pic_color/core/common/widgets/app_primary_button.dart';
import 'package:pic_color/core/theme/theme.dart';

/// Full-screen card shown instead of a frozen frame: blank picture, declined
/// consent or a failed capture.
class CaptureNoticeCardWidget extends StatelessWidget {
  const CaptureNoticeCardWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.retryLabel,
    required this.closeLabel,
    required this.onRetry,
    required this.onClose,
  });

  final IconData icon;
  final String title;
  final String message;
  final String retryLabel;
  final String closeLabel;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.symmetric(horizontal: 24),
      padding: const EdgeInsetsDirectional.all(20),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.warning, size: 28),
          const SizedBox(height: 12),
          Text(title, style: context.textStyles.title),
          const SizedBox(height: 8),
          Text(message, style: context.textStyles.hint),
          const SizedBox(height: 20),
          AppPrimaryButton(label: retryLabel, onPressed: onRetry),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onClose,
              child: Text(
                closeLabel,
                style: context.textStyles.button.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
