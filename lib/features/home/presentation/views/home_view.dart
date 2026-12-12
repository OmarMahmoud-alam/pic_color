import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/home/presentation/sections/bubble_switch_section.dart';
import 'package:pic_color/features/home/presentation/sections/gallery_section.dart';
import 'package:pic_color/features/home/presentation/sections/home_listener_section.dart';
import 'package:pic_color/features/home/presentation/sections/recent_colors_section.dart';
import 'package:pic_color/translate/translate.dart';

/// FigCraft 02 Home.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeListenerSection(
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 20),
            children: [
              Text(context.tr.homeTitle, style: context.textStyles.h1),
              const SizedBox(height: 24),
              const BubbleSwitchSection(),
              const SizedBox(height: 16),
              const GallerySection(),
              const SizedBox(height: 32),
              const RecentColorsSection(),
            ],
          ),
        ),
      ),
    );
  }
}
