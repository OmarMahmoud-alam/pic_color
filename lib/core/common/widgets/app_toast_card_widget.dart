import 'package:pic_color/translate/translate.dart';
import 'package:flutter/material.dart';

import 'package:pic_color/core/common/widgets/app_toast_kind.dart';
import 'package:pic_color/core/theme/theme.dart';

/// The floating card a toast is made of. Pure UI — it knows nothing about
/// overlays, timers or who asked for it.
///
/// It is a light card with a tinted glyph rather than the usual dark snackbar
/// slab: it lands on top of the app's purple headers, where a dark bar would
/// disappear. The hairline countdown along the bottom is the only decoration
/// — it lets the provider see the message leaving and swipe it away early.
class AppToastCardWidget extends StatelessWidget {
  final String message;
  final AppToastKind kind;

  /// How long the countdown bar takes to empty. Must match the lifetime the
  /// caller scheduled, or the bar lies about the time left.
  final Duration duration;
  final VoidCallback onClose;

  const AppToastCardWidget({
    super.key,
    required this.message,
    required this.kind,
    required this.duration,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.border),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Ordered start -> end (glyph, copy, close); the Row mirrors itself
          // under RTL, so nothing is positioned by hand.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ToastGlyph(kind: kind),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kind.titleKey.tr(context),
                      style: context.textStyles.toastTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: context.textStyles.toastMessage,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _ToastCloseButton(onClose: onClose),
            ],
          ),
          const SizedBox(height: 12),
          _ToastCountdownBar(color: kind.accent(context), duration: duration),
        ],
      ),
    );
  }
}

/// The tinted disc carrying the kind's glyph.
class _ToastGlyph extends StatelessWidget {
  final AppToastKind kind;

  const _ToastGlyph({required this.kind});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: kind.accent(context).withValues(alpha: 0.10),
        shape: BoxShape.circle,
      ),
      child: Icon(kind.icon, size: 20, color: kind.accent(context)),
    );
  }
}

/// Manual dismiss affordance, for when the provider has already read it.
class _ToastCloseButton extends StatelessWidget {
  final VoidCallback onClose;

  const _ToastCloseButton({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClose,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(2),
        child: Icon(
          Icons.close_rounded,
          size: 18,
          color: context.colors.textPlaceholder,
        ),
      ),
    );
  }
}

/// Depleting hairline showing how much of the toast's life is left. Driven by
/// a one-shot tween rather than a controller — the card is built once and the
/// bar never needs re-targeting, so it needs no ticker of its own to dispose.
class _ToastCountdownBar extends StatelessWidget {
  final Color color;
  final Duration duration;

  const _ToastCountdownBar({required this.color, required this.duration});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 2,
        child: ColoredBox(
          color: color.withValues(alpha: 0.12),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 1, end: 0),
            duration: duration,
            curve: Curves.linear,
            builder: (context, value, child) {
              return Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: value.clamp(0.0, 1.0),
                  heightFactor: 1,
                  child: child,
                ),
              );
            },
            child: ColoredBox(color: color),
          ),
        ),
      ),
    );
  }
}
