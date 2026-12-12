/// Import this wherever text is translated or the locale is read/changed.
///
/// - `context.tr.someKey` — typed getter from the generated
///   [AppLocalizations] (edit `l10n/app_*.arb`, then `flutter gen-l10n`).
/// - `'some.key'.tr(context)` — resolve a key carried as a string.
/// - `context.locale`, `context.setLocale('en')`.
library;

export 'app_locale.dart';
export 'generated/app_localizations.dart';
export 'locale_keys.dart';
export 'localization_helper.dart';
export 'translate_x.dart';
