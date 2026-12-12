import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/intro/splash/presentation/sections/splash_listener_section.dart';
import 'package:pic_color/features/intro/splash/presentation/sections/splash_logo_section.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The app background, as the native launch screen: no flash.
      backgroundColor: context.colors.background,
      body: const SplashListenerSection(child: SplashLogoSection()),
    );
  }
}
