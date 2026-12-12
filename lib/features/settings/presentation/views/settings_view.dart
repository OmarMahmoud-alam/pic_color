import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/settings/presentation/sections/settings_body_section.dart';
import 'package:pic_color/features/settings/presentation/sections/settings_listener_section.dart';
import 'package:pic_color/translate/translate.dart';

/// FigCraft 04 Settings (F08).
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsListenerSection(
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 20),
                child: Text(
                  context.tr.settingsTitle,
                  style: context.textStyles.h1,
                ),
              ),
              const Expanded(child: SettingsBodySection()),
            ],
          ),
        ),
      ),
    );
  }
}
