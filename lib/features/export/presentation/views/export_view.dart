import 'package:flutter/material.dart';

import 'package:pic_color/features/export/presentation/sections/export_actions_section.dart';
import 'package:pic_color/features/export/presentation/sections/export_body_section.dart';
import 'package:pic_color/features/export/presentation/sections/export_listener_section.dart';
import 'package:pic_color/translate/translate.dart';

/// Export a palette, a collection or a seed theme (F15, F16).
class ExportView extends StatelessWidget {
  const ExportView({super.key});

  @override
  Widget build(BuildContext context) {
    return ExportListenerSection(
      child: Scaffold(
        appBar: AppBar(title: Text(context.tr.exportTitle)),
        body: const ExportBodySection(),
        bottomNavigationBar: const ExportActionsSection(),
      ),
    );
  }
}
