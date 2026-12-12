import 'package:flutter/widgets.dart';
import 'package:responsive_framework/responsive_framework.dart';

import 'app_breakpoints.dart';

/// Installs `responsive_framework` under [MaterialApp] and picks the sizing
/// strategy per breakpoint. Pass it as `MaterialApp.router(builder:)`.
///
/// - **Mobile** — [ResponsiveScaledBox] scales the tree from
///   [AppBreakpoints.designWidth] to the device width, so design-pixel sizes
///   keep their proportions (the role `flutter_screenutil` used to play).
/// - **Tablet / desktop** — no scaling; the page is centred and capped at
///   [AppBreakpoints.maxContentWidth] by [MaxWidthBox] so a phone layout
///   does not stretch across a 12" screen. Per-breakpoint layout differences
///   are made with `context.isTablet` / `context.responsive()` (see
///   `responsive_x.dart`), not by scaling.
class AppResponsiveBuilder extends StatelessWidget {
  const AppResponsiveBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBreakpoints.builder(
      breakpoints: AppBreakpoints.list,
      child: Builder(
        builder: (context) {
          final breakpoints = ResponsiveBreakpoints.of(context);
          if (breakpoints.isMobile) {
            return ResponsiveScaledBox(
              width: AppBreakpoints.designWidth,
              child: child,
            );
          }
          return MaxWidthBox(
            maxWidth: AppBreakpoints.maxContentWidth,
            child: child,
          );
        },
      ),
    );
  }
}
