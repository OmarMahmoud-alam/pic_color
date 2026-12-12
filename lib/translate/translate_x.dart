import 'package:flutter/widgets.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'app_locale.dart';
import 'generated/app_localizations.dart';
import 'locale_keys.dart';

/// `context.tr.loginTitle` — the typed way to produce user-facing text.
extension TranslateContextX on BuildContext {
  AppLocalizations get tr => AppLocalizations.of(this);

  /// The locale currently on screen.
  Locale get locale => Localizations.localeOf(this);

  bool get isArabic => locale.languageCode == AppLocale.arabic.languageCode;

  /// Switches the whole app to [code] (`'ar'` / `'en'`) and persists it.
  Future<void> setLocale(String code) =>
      sl<AppLocaleController>().setLocale(Locale(code));
}

/// `'login.invalidPhone'.tr(context)` — for keys that travel as strings
/// (cubit state, `Failure.message`). Unknown strings (e.g. a raw server
/// message) are returned unchanged, so a backend message still shows.
extension TranslateKeyX on String {
  String tr(BuildContext context) => LocaleKeys.resolve(context.tr, this);
}
