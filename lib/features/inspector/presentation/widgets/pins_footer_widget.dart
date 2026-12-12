import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Pins mode's bottom card: what is going on, capture again and ✕.
class PinsFooterWidget extends StatelessWidget {
  const PinsFooterWidget({
    super.key,
    required this.message,
    required this.loading,
    required this.onCaptureAgain,
    required this.onClose,
  });

  final String message;
  final bool loading;
  final VoidCallback onCaptureAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.border),
      ),
      child: Row(
        children: [
          if (loading) ...[
            const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(message, style: context.textStyles.hint)),
          IconButton.outlined(
            tooltip: context.tr.inspectorCaptureAgain,
            onPressed: onCaptureAgain,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 6),
          IconButton.outlined(
            tooltip: context.tr.inspectorClose,
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}
