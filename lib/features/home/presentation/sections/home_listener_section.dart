import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/features/home/presentation/cubit/home_cubit.dart';
import 'package:pic_color/features/home/presentation/cubit/recent_colors_cubit.dart';
import 'package:pic_color/features/permissions/router/permissions_names.dart';

/// Re-checks on every resume and sends the user back to the permissions
/// screen when a required one was revoked (FR-007, FR-021).
class HomeListenerSection extends StatefulWidget {
  const HomeListenerSection({super.key, required this.child});

  final Widget child;

  @override
  State<HomeListenerSection> createState() => _HomeListenerSectionState();
}

class _HomeListenerSectionState extends State<HomeListenerSection> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        unawaited(context.read<HomeCubit>().load());
        unawaited(context.read<RecentColorsCubit>().load());
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (previous, current) =>
          current.permissionsMissing && !previous.permissionsMissing,
      listener: (context, _) => context.go(PermissionsRouterNames.path),
      child: widget.child,
    );
  }
}
