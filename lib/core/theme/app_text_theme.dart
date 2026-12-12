import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Typography scale, colored from an [AppPalette] so text follows the theme.
/// Read it with `context.textStyles.body`. Sizes are design-px (375
/// artboard) — see `core/responsive/`.
///
/// Adding a style = one field + one line in [AppTextTheme.from] + `copyWith`
/// + `lerp`. Do not create ad-hoc `TextStyle`s in widgets; derive with
/// `copyWith` from one of these.
class AppTextTheme extends ThemeExtension<AppTextTheme> {
  const AppTextTheme({
    required this.h1,
    required this.title,
    required this.body,
    required this.label,
    required this.hint,
    required this.button,
    required this.link,
    required this.otpDigit,
    required this.headerTitle,
    required this.headerSubtitle,
    required this.pageTitle,
    required this.cardTitle,
    required this.sectionTitle,
    required this.onboardingTitle,
    required this.onboardingSubtitle,
    required this.onboardingActionLabel,
    required this.toastTitle,
    required this.toastMessage,
  });

  static const String fontFamily = 'ReadexPro';

  /// Builds the scale for a palette. Every color here is a palette role.
  factory AppTextTheme.from(AppPalette p) {
    TextStyle s(
      double size,
      FontWeight weight,
      Color color, {
      double? height,
      double? letterSpacing,
    }) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );

    return AppTextTheme(
      h1: s(24, FontWeight.w700, p.textPrimary, height: 1.4),
      title: s(20, FontWeight.w600, p.textPrimary, height: 1.4),
      body: s(15, FontWeight.w400, p.textPrimary, height: 1.5),
      label: s(16, FontWeight.w400, p.textSecondary),
      hint: s(14, FontWeight.w400, p.textHint),
      button: s(16, FontWeight.w500, p.onPrimary),
      link: s(14, FontWeight.w500, p.primaryDark),
      otpDigit: s(20, FontWeight.w600, p.textPrimary),
      // Purple-header pages
      headerTitle: s(
        28,
        FontWeight.w600,
        p.onPrimary,
        height: 1.3,
        letterSpacing: -0.5,
      ),
      headerSubtitle: s(12, FontWeight.w400, p.onPrimary, height: 1.5),
      pageTitle: s(20, FontWeight.w600, p.onPrimary),
      // Cards & lists
      cardTitle: s(14, FontWeight.w500, p.textPrimary),
      sectionTitle: s(16, FontWeight.w600, p.textPrimary),
      // Onboarding (drawn over primaryDeep)
      onboardingTitle: s(24, FontWeight.w600, p.onPrimary, height: 1.4),
      onboardingSubtitle: s(
        16,
        FontWeight.w400,
        p.onPrimary.withValues(alpha: 0.85),
        height: 1.6,
      ),
      onboardingActionLabel: s(16, FontWeight.w500, p.onPrimary, height: 1.6),
      // Toast
      toastTitle: s(14, FontWeight.w600, p.textStrong),
      toastMessage: s(13, FontWeight.w400, p.textSecondary, height: 1.4),
    );
  }

  final TextStyle h1;
  final TextStyle title;
  final TextStyle body;
  final TextStyle label;
  final TextStyle hint;
  final TextStyle button;
  final TextStyle link;
  final TextStyle otpDigit;
  final TextStyle headerTitle;
  final TextStyle headerSubtitle;
  final TextStyle pageTitle;
  final TextStyle cardTitle;
  final TextStyle sectionTitle;
  final TextStyle onboardingTitle;
  final TextStyle onboardingSubtitle;
  final TextStyle onboardingActionLabel;
  final TextStyle toastTitle;
  final TextStyle toastMessage;

  List<TextStyle> get _all => [
    h1,
    title,
    body,
    label,
    hint,
    button,
    link,
    otpDigit,
    headerTitle,
    headerSubtitle,
    pageTitle,
    cardTitle,
    sectionTitle,
    onboardingTitle,
    onboardingSubtitle,
    onboardingActionLabel,
    toastTitle,
    toastMessage,
  ];

  AppTextTheme _fromList(List<TextStyle> l) => AppTextTheme(
    h1: l[0],
    title: l[1],
    body: l[2],
    label: l[3],
    hint: l[4],
    button: l[5],
    link: l[6],
    otpDigit: l[7],
    headerTitle: l[8],
    headerSubtitle: l[9],
    pageTitle: l[10],
    cardTitle: l[11],
    sectionTitle: l[12],
    onboardingTitle: l[13],
    onboardingSubtitle: l[14],
    onboardingActionLabel: l[15],
    toastTitle: l[16],
    toastMessage: l[17],
  );

  @override
  AppTextTheme copyWith({
    TextStyle? h1,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? hint,
    TextStyle? button,
    TextStyle? link,
    TextStyle? otpDigit,
    TextStyle? headerTitle,
    TextStyle? headerSubtitle,
    TextStyle? pageTitle,
    TextStyle? cardTitle,
    TextStyle? sectionTitle,
    TextStyle? onboardingTitle,
    TextStyle? onboardingSubtitle,
    TextStyle? onboardingActionLabel,
    TextStyle? toastTitle,
    TextStyle? toastMessage,
  }) {
    return AppTextTheme(
      h1: h1 ?? this.h1,
      title: title ?? this.title,
      body: body ?? this.body,
      label: label ?? this.label,
      hint: hint ?? this.hint,
      button: button ?? this.button,
      link: link ?? this.link,
      otpDigit: otpDigit ?? this.otpDigit,
      headerTitle: headerTitle ?? this.headerTitle,
      headerSubtitle: headerSubtitle ?? this.headerSubtitle,
      pageTitle: pageTitle ?? this.pageTitle,
      cardTitle: cardTitle ?? this.cardTitle,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      onboardingTitle: onboardingTitle ?? this.onboardingTitle,
      onboardingSubtitle: onboardingSubtitle ?? this.onboardingSubtitle,
      onboardingActionLabel:
          onboardingActionLabel ?? this.onboardingActionLabel,
      toastTitle: toastTitle ?? this.toastTitle,
      toastMessage: toastMessage ?? this.toastMessage,
    );
  }

  @override
  AppTextTheme lerp(ThemeExtension<AppTextTheme>? other, double t) {
    if (other is! AppTextTheme) return this;
    final a = _all, b = other._all;
    return _fromList([
      for (var i = 0; i < a.length; i++) TextStyle.lerp(a[i], b[i], t)!,
    ]);
  }
}
