import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'generated/app_localizations.dart';

/// The languages the app ships and which one it starts in.
///
/// Arabic is the fallback, which is what makes the app RTL by default. The
/// full list is derived from the generated [AppLocalizations] so adding a
/// language is just a new `app_<code>.arb` + `flutter gen-l10n`.
class AppLocale {
  const AppLocale._();

  static const Locale arabic = Locale('ar');
  static const Locale english = Locale('en');

  static const Locale fallback = arabic;

  static List<Locale> get supported => AppLocalizations.supportedLocales;

  static bool isSupported(Locale locale) =>
      supported.any((l) => l.languageCode == locale.languageCode);
}

/// Holds the locale on screen and persists the user's choice.
///
/// Registered as a singleton in the service locator; [App] rebuilds
/// `MaterialApp.locale` from it, and `context.setLocale(...)` (see
/// `translate_x.dart`) is the one way to change it.
class AppLocaleController extends ChangeNotifier {
  AppLocaleController._(this._locale);

  static const String _key = 'preferred_locale';

  Locale _locale;

  Locale get locale => _locale;

  /// Restores the persisted locale, or falls back to [AppLocale.fallback].
  static Future<AppLocaleController> restore() async {
    final preferences = await SharedPreferences.getInstance();
    final code = preferences.getString(_key);
    final saved = code == null ? null : Locale(code);
    final locale = saved != null && AppLocale.isSupported(saved)
        ? saved
        : AppLocale.fallback;
    return AppLocaleController._(locale);
  }

  /// The other engine may have changed the language: re-read it.
  Future<void> reload() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    final code = preferences.getString(_key);
    final saved = code == null ? null : Locale(code);
    if (saved == null || !AppLocale.isSupported(saved) || saved == _locale) {
      return;
    }
    _locale = saved;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (!AppLocale.isSupported(locale) || locale == _locale) return;
    _locale = locale;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, locale.languageCode);
  }
}
