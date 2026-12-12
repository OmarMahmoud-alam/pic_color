import 'package:flutter/material.dart';

import 'package:pic_color/features/theme_diff/presentation/sections/theme_diff_body_section.dart';
import 'package:pic_color/translate/translate.dart';

/// F34: what changed in an app's colors between two saved versions.
class ThemeDiffView extends StatelessWidget {
  const ThemeDiffView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr.diffTitle)),
      body: const ThemeDiffBodySection(),
    );
  }
}
