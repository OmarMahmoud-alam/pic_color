import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import 'package:pic_color/core/Router/app_router.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'app_locale.dart';
import 'generated/app_localizations.dart';

/// Locale utilities usable **without a [BuildContext]** — services, cubits
/// that must format something, dialogs opened from the root navigator.
///
/// Inside the widget tree prefer the context extensions in
/// `translate_x.dart` (`context.tr`, `context.locale`, `context.setLocale`)
/// and Flutter's directional widgets (`EdgeInsetsDirectional`,
/// `AlignmentDirectional`, `BorderRadiusDirectional`), which mirror by
/// themselves. The mirroring helpers here exist for the few places that
/// build geometry outside a tree (custom painters, overlay entries).
///
/// State lives in [AppLocaleController]; this class never stores its own.
abstract final class LocalizationHelper {
  static AppLocaleController get _controller => sl<AppLocaleController>();

  static GlobalKey<NavigatorState> get navigatorKey => AppRouter.navigatorKey;

  /// Translations resolved through the root navigator. Only valid after the
  /// first frame; throws before `runApp` has built the router.
  static AppLocalizations get tr =>
      AppLocalizations.of(navigatorKey.currentContext!);

  static Locale get currentLocale => _controller.locale;

  static String get languageCode => currentLocale.languageCode;

  /// Native display names, keyed by language code. Add a language here when
  /// adding its `.arb` file.
  static const Map<String, String> localeNames = {
    'ar': 'العربية',
    'en': 'English',
  };

  static List<String> get localNames =>
      AppLocale.supported.map((l) => localeNames[l.languageCode]!).toList();

  static String get currentLocalName =>
      localeNames[languageCode] ?? languageCode;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      AppLocalizations.delegate;

  /// Switch by language code (`'en'`) — persisted, app rebuilds.
  static Future<void> setLocale(String languageCode) =>
      _controller.setLocale(Locale(languageCode));

  /// Switch by native display name (`'English'`), e.g. from a picker fed by
  /// [localNames]. Unknown names are ignored.
  static Future<void> setLocaleByName(String languageName) {
    final code = localeNames.entries
        .where((e) => e.value == languageName)
        .map((e) => e.key)
        .firstOrNull;
    return code == null ? Future.value() : setLocale(code);
  }

  // --- Direction ------------------------------------------------------------

  static bool get isRTL => languageCode == AppLocale.arabic.languageCode;

  static TextDirection get textDirection =>
      isRTL ? TextDirection.rtl : TextDirection.ltr;

  /// Physical alignment for the *start* side. Prefer
  /// `CrossAxisAlignment.start`, which already mirrors under RTL.
  static CrossAxisAlignment get crossAxisAlignmentStart =>
      isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start;

  static MainAxisAlignment get mainAxisAlignmentStart =>
      isRTL ? MainAxisAlignment.end : MainAxisAlignment.start;

  /// Start/end padding that mirrors with the locale. Same as
  /// `EdgeInsetsDirectional.only` but resolved now, for code with no
  /// [Directionality] ancestor.
  static EdgeInsets padding({
    double start = 0,
    double end = 0,
    double top = 0,
    double bottom = 0,
  }) {
    return EdgeInsetsDirectional.only(
      start: start,
      end: end,
      top: top,
      bottom: bottom,
    ).resolve(textDirection);
  }

  /// Corner radii named by start/end, resolved for the current direction.
  static BorderRadius borderRadius({
    double topStart = 0,
    double topEnd = 0,
    double bottomStart = 0,
    double bottomEnd = 0,
  }) {
    return BorderRadiusDirectional.only(
      topStart: Radius.circular(topStart),
      topEnd: Radius.circular(topEnd),
      bottomStart: Radius.circular(bottomStart),
      bottomEnd: Radius.circular(bottomEnd),
    ).resolve(textDirection);
  }

  // --- Formatting -----------------------------------------------------------

  /// `1234.5` → `1,234.50` / `١٬٢٣٤٫٥٠` per locale.
  static String formatNumber(num number, {int decimals = 2}) {
    final pattern = decimals == 0 ? '#,##0' : '#,##0.${'0' * decimals}';
    return NumberFormat(pattern, languageCode).format(number);
  }

  static String get currencySymbol => isRTL ? 'ر.س' : 'SAR';

  /// Amount + symbol in the locale's reading order (`SAR 12.00` / `12.00 ر.س`).
  static String formatCurrency(num amount, {int decimals = 2}) {
    final value = formatNumber(amount, decimals: decimals);
    return isRTL ? '$value $currencySymbol' : '$currencySymbol $value';
  }

  /// `2026-09-20` style date in the locale's numerals.
  static String formatDate(DateTime date) =>
      DateFormat.yMd(languageCode).format(date);

  static String formatDateTime(DateTime date) =>
      DateFormat.yMd(languageCode).add_jm().format(date);
}
