import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// The bottom bar around الرئيسية / المكتبة / الإعدادات (FigCraft 02–04).
/// Each tab keeps its own stack and state.
class MainShellView extends StatelessWidget {
  const MainShellView({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      (Icons.colorize_rounded, context.tr.navHome),
      (Icons.grid_view_rounded, context.tr.navLibrary),
      (Icons.tune_rounded, context.tr.navSettings),
    ].take(shell.route.branches.length);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: context.colors.background,
        indicatorColor: context.colors.surfaceMuted,
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        destinations: [
          for (final (icon, label) in tabs)
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
