import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/overlay_bubble/presentation/cubit/overlay_bubble_cubit.dart';
import 'package:pic_color/features/overlay_bubble/presentation/widgets/capture_notice_card_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// A notice card over a dimmed backdrop. Tapping the backdrop closes it.
class CaptureNoticeWidget extends StatelessWidget {
  const CaptureNoticeWidget({
    super.key,
    required this.notice,
    required this.errorKey,
    required this.onRetry,
    required this.onClose,
  });

  final CaptureNotice notice;

  /// Translation key of the failure; used by [CaptureNotice.failed] only.
  final String? errorKey;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final (icon, title, message) = switch (notice) {
      CaptureNotice.blocked => (
        Icons.visibility_off_rounded,
        context.tr.overlayBubbleBlockedTitle,
        context.tr.overlayBubbleBlockedMessage,
      ),
      CaptureNotice.consent => (
        Icons.screenshot_monitor_rounded,
        context.tr.overlayBubbleConsentTitle,
        context.tr.overlayBubbleConsentMessage,
      ),
      CaptureNotice.failed => (
        Icons.error_outline_rounded,
        context.tr.overlayBubbleFailedTitle,
        (errorKey ?? LocaleKeys.errorsUnknown).tr(context),
      ),
    };
    return GestureDetector(
      onTap: onClose,
      child: ColoredBox(
        color: context.colors.background.withValues(alpha: 0.72),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: CaptureNoticeCardWidget(
              icon: icon,
              title: title,
              message: message,
              retryLabel: context.tr.overlayBubbleTryAgain,
              closeLabel: context.tr.overlayBubbleClose,
              onRetry: onRetry,
              onClose: onClose,
            ),
          ),
        ),
      ),
    );
  }
}
