import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/features/home/router/home_names.dart';
import 'package:pic_color/features/permissions/presentation/cubit/permissions_cubit.dart';

/// Re-reads the steps whenever the user comes back from a system screen
/// (FR-019) and goes home once the bubble has started.
class PermissionsListenerSection extends StatefulWidget {
  const PermissionsListenerSection({super.key, required this.child});

  final Widget child;

  @override
  State<PermissionsListenerSection> createState() =>
      _PermissionsListenerSectionState();
}

class _PermissionsListenerSectionState
    extends State<PermissionsListenerSection> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(context.read<PermissionsCubit>().refresh()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PermissionsCubit, PermissionsState>(
      listenWhen: (previous, current) =>
          current.startStatus.isSuccess && !previous.startStatus.isSuccess,
      listener: (context, _) => context.go(HomeRouterNames.path),
      child: widget.child,
    );
  }
}
