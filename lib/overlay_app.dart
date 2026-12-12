import 'package:flutter/material.dart';

import 'package:pic_color/core/Router/overlay_router.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Root widget of the overlay engine. Same locale, theme and RTL setup as
/// [App], but a transparent canvas: the window floats over other apps.
class OverlayApp extends StatelessWidget {
  const OverlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = sl<AppLocaleController>();
    final theme = sl<AppThemeController>();
    return ListenableBuilder(
      listenable: Listenable.merge([locale, theme]),
      builder: (context, _) {
        final data = AppTheme.build(
          theme.resolve(MediaQuery.platformBrightnessOf(context)),
        );
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          color: Colors.transparent,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocale.supported,
          locale: locale.locale,
          theme: data.copyWith(
            scaffoldBackgroundColor: Colors.transparent,
            canvasColor: Colors.transparent,
          ),
          routerConfig: OverlayRouter.router,
        );
      },
    );
  }
}
