import 'package:flutter/material.dart';

import 'package:pic_color/features/permissions/data/models/permission_step.dart';
import 'package:pic_color/features/permissions/presentation/widgets/permission_card_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// A [PermissionCardWidget] filled in for one [PermissionStep].
class PermissionStepCardWidget extends StatelessWidget {
  const PermissionStepCardWidget({
    super.key,
    required this.step,
    required this.onAllow,
  });

  final PermissionStep step;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final (icon, title, reason) = switch (step.kind) {
      PermissionKind.overlay => (
        Icons.layers_outlined,
        context.tr.permissionsOverlayTitle,
        context.tr.permissionsOverlayReason,
      ),
      PermissionKind.notifications => (
        Icons.notifications_none_rounded,
        context.tr.permissionsNotificationsTitle,
        context.tr.permissionsNotificationsReason,
      ),
      PermissionKind.usageAccess => (
        Icons.show_chart_rounded,
        context.tr.permissionsUsageTitle,
        context.tr.permissionsUsageReason,
      ),
    };
    return PermissionCardWidget(
      icon: icon,
      title: title,
      reason: reason,
      isGranted: step.isGranted,
      allowLabel: context.tr.permissionsAllow,
      grantedLabel: context.tr.permissionsGranted,
      onAllow: onAllow,
    );
  }
}
