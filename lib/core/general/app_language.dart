import 'package:flutter/widgets.dart';

/// The language code the API should answer in, readable synchronously.
///
/// The network layer needs the current locale on every request, but the
/// locale lives in an [InheritedWidget] ([EasyLocalization]) that no data
/// source has a [BuildContext] for. This holder bridges the two: [App]
/// pushes the locale in whenever it changes, and [DioConsumer] reads [code]
/// while building the `Accept-Language` header.
///
/// This matters beyond politeness: the static content pages
/// (`general/api/v1/pages/...`) are translated by the server from that
/// header alone, so a stale value returns the wrong language for content the
/// app cannot translate itself.
class AppLanguage {
  /// Matches `main.dart`'s `fallbackLocale`/`startLocale`, so the very first
  /// request — which fires before the first frame — already asks for the
  /// language the app is about to draw.
  static const String fallbackCode = 'en';

  String _code = fallbackCode;

  String get code => _code;

  void update(Locale locale) => _code = locale.languageCode;
}
