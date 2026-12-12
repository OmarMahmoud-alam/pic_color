import 'package:flutter/material.dart';

import 'package:pic_color/core/animation/app_motion.dart';
import 'package:pic_color/core/theme/theme.dart';

/// The three things a toast can be telling the provider.
enum AppToastKind { success, failure, info }

extension AppToastKindX on AppToastKind {
  /// Color of the glyph, its tinted disc and the countdown bar. One accent
  /// per kind is the whole of the toast's color scheme — the card itself
  /// stays white so it reads on top of the app's purple headers.
  Color accent(BuildContext context) => switch (this) {
    AppToastKind.success => context.colors.success,
    AppToastKind.failure => context.colors.error,
    AppToastKind.info => context.colors.primary,
  };

  IconData get icon => switch (this) {
    AppToastKind.success => Icons.check_rounded,
    AppToastKind.failure => Icons.error_outline_rounded,
    AppToastKind.info => Icons.info_outline_rounded,
  };

  /// Localization key for the bold line above the message.
  String get titleKey => switch (this) {
    AppToastKind.success => 'common.toast.successTitle',
    AppToastKind.failure => 'common.toast.failureTitle',
    AppToastKind.info => 'common.toast.infoTitle',
  };

  /// A failure has to be read, not glimpsed, so it lingers.
  Duration get duration => switch (this) {
    AppToastKind.failure => AppMotion.toastLong,
    _ => AppMotion.toast,
  };
}
