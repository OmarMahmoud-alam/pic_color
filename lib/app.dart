import 'package:flutter/material.dart';

import 'package:pic_color/core/Router/app_router.dart';
import 'package:pic_color/core/general/app_language.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/core/responsive/app_responsive_builder.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Root app widget. The locale (and the RTL default that follows from it)
/// comes from [AppLocaleController]; translations are the generated
/// [AppLocalizations] under `lib/translate/`.
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final AppLocaleController _localeController = sl<AppLocaleController>();
  final AppThemeController _themeController = sl<AppThemeController>();

  @override
  void initState() {
    super.initState();
    _localeController.addListener(_onLocaleChanged);
    _onLocaleChanged();
  }

  void _onLocaleChanged() => sl<AppLanguage>().update(_localeController.locale);

  @override
  void dispose() {
    _localeController.removeListener(_onLocaleChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_localeController, _themeController]),
      builder: (context, _) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => context.tr.appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocale.supported,
        locale: _localeController.locale,
        theme: AppTheme.build(
          _themeController.resolve(MediaQuery.platformBrightnessOf(context)),
        ),
        routerConfig: AppRouter.router,
        builder: (context, child) => AppResponsiveBuilder(child: child!),
      ),
    );
  }
}
