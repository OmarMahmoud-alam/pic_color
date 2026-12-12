import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:pic_color/core/animation/app_fade_slide_in.dart';
import 'package:pic_color/core/common/widgets/app_placeholder_action_widget.dart';
import 'package:pic_color/core/common/widgets/app_placeholder_kind.dart';
import 'package:pic_color/core/theme/theme.dart';

/// The app's single "this screen has no content" placeholder — used for both
/// empty results and load failures, everywhere. Pure UI: copy, glyph and the
/// action callback all arrive as parameters.
///
/// One widget serves both cases on purpose. A provider who learns the shape
/// (emblem, title, one line of explanation, optional action) reads any of
/// these screens instantly; what tells the two apart is the [kind] — its
/// color, its glyph and its copy — never a different layout.
///
/// Deliberately quiet: a soft tinted circle, a glyph, two lines of text. An
/// empty screen is a normal state, so it should look composed rather than
/// decorated; the only motion is the app's standard entrance fade.
///
/// Set [compact] when the placeholder sits inside a card or a section rather
/// than owning the whole screen: it shrinks the emblem and the spacing, and
/// drops the entrance stagger so it doesn't compete with the animation of the
/// block that already contains it.
class AppPlaceholderWidget extends StatelessWidget {
  final AppPlaceholderKind kind;
  final String title;
  final String? message;
  final IconData? icon;
  final String? svgAsset;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  const AppPlaceholderWidget({
    super.key,
    required this.title,
    this.kind = AppPlaceholderKind.empty,
    this.message,
    this.icon,
    this.svgAsset,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasAction = actionLabel != null && onAction != null;

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: compact ? 20 : 32,
        vertical: compact ? 24 : 40,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Staggered(
            index: 0,
            enabled: !compact,
            child: _PlaceholderEmblem(
              icon: icon ?? kind.defaultIcon,
              svgAsset: svgAsset,
              accent: kind.accent(context),
              diameter: compact ? 64 : 84,
            ),
          ),
          SizedBox(height: compact ? 14 : 20),
          _Staggered(
            index: 1,
            enabled: !compact,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: compact
                  ? context.textStyles.cardTitle
                  : context.textStyles.sectionTitle,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            _Staggered(
              index: 2,
              enabled: !compact,
              child: Text(
                message!,
                textAlign: TextAlign.center,
                style: context.textStyles.hint,
              ),
            ),
          ],
          if (hasAction) ...[
            SizedBox(height: compact ? 14 : 24),
            _Staggered(
              index: 3,
              enabled: !compact,
              child: AppPlaceholderActionWidget(
                label: actionLabel!,
                accent: kind.accent(context),
                onPressed: onAction!,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The tinted disc holding the glyph. Flat and low-contrast on purpose — it
/// frames the icon without becoming the loudest thing on the screen.
class _PlaceholderEmblem extends StatelessWidget {
  final IconData icon;
  final String? svgAsset;
  final Color accent;
  final double diameter;

  const _PlaceholderEmblem({
    required this.icon,
    required this.svgAsset,
    required this.accent,
    required this.diameter,
  });

  @override
  Widget build(BuildContext context) {
    final glyphSize = diameter * 0.42;
    final tint = accent.withValues(alpha: 0.10);

    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
      child: svgAsset == null
          ? Icon(icon, size: glyphSize, color: accent)
          : SvgPicture.asset(
              svgAsset!,
              width: glyphSize,
              height: glyphSize,
              colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
            ),
    );
  }
}

/// Applies the shared entrance stagger, or passes the child straight through
/// in compact mode. Keeps the branch out of the build body above, which would
/// otherwise repeat the same conditional four times.
class _Staggered extends StatelessWidget {
  final int index;
  final bool enabled;
  final Widget child;

  const _Staggered({
    required this.index,
    required this.enabled,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return AppFadeSlideIn(index: index, child: child);
  }
}
