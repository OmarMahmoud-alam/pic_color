import 'package:flutter/widgets.dart';
import 'package:responsive_framework/responsive_framework.dart';

/// Breakpoint queries for the widget tree. Use these for layout decisions
/// (one column vs two, hide a side panel) — never for scaling numbers.
extension ResponsiveX on BuildContext {
  ResponsiveBreakpointsData get _breakpoints => ResponsiveBreakpoints.of(this);

  bool get isMobile => _breakpoints.isMobile;
  bool get isTablet => _breakpoints.isTablet;
  bool get isDesktop => _breakpoints.isDesktop;

  /// Picks a value per breakpoint, falling back to the next smaller one:
  /// `context.responsive(mobile: 1, tablet: 2, desktop: 3)`.
  T responsive<T>({required T mobile, T? tablet, T? desktop}) {
    if (isDesktop) return desktop ?? tablet ?? mobile;
    if (isTablet) return tablet ?? mobile;
    return mobile;
  }
}
