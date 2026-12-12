import 'package:responsive_framework/responsive_framework.dart';

/// Breakpoints and the design reference width for `responsive_framework`.
///
/// Every size in the app is written in **design pixels** against a 375-wide
/// artboard (the Figma frame). On phones [AppResponsiveBuilder] scales the
/// whole tree from [designWidth] to the real width, which is what lets a
/// widget say `height: 56` and get the same proportions on a 320- and a
/// 430-wide device. On tablets/desktop the layout is clamped instead of
/// stretched — see [AppResponsiveBuilder].
class AppBreakpoints {
  const AppBreakpoints._();

  /// Width of the design artboard. All plain numeric sizes assume this.
  static const double designWidth = 375;

  static const double mobileMax = 600;
  static const double tabletMax = 1024;

  /// Widest a phone-designed page is allowed to grow on large screens.
  static const double maxContentWidth = 600;

  static const List<Breakpoint> list = [
    Breakpoint(start: 0, end: mobileMax, name: MOBILE),
    Breakpoint(start: mobileMax + 1, end: tabletMax, name: TABLET),
    Breakpoint(start: tabletMax + 1, end: double.infinity, name: DESKTOP),
  ];
}
