import 'package:flutter/material.dart';

import 'package:pic_color/features/permissions/presentation/sections/permission_steps_section.dart';
import 'package:pic_color/features/permissions/presentation/sections/permissions_listener_section.dart';
import 'package:pic_color/features/permissions/presentation/sections/permissions_start_section.dart';
import 'package:pic_color/features/permissions/presentation/widgets/permissions_header_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// FigCraft 01 Onboarding: one screen with every permission step.
class PermissionsView extends StatelessWidget {
  const PermissionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return PermissionsListenerSection(
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 32, 20, 16),
                  children: [
                    PermissionsHeaderWidget(
                      title: context.tr.permissionsTitle,
                      subtitle: context.tr.permissionsSubtitle,
                    ),
                    const SizedBox(height: 28),
                    const PermissionStepsSection(),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsetsDirectional.fromSTEB(20, 8, 20, 20),
                child: PermissionsStartSection(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
