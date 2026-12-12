import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:pic_color/features/settings/presentation/views/settings_view.dart';
import 'settings_names.dart';

class SettingsRouter {
  const SettingsRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: SettingsRouterNames.path,
      builder: (context, state) => BlocProvider(
        create: (_) => SettingsCubit(sl())..load(),
        child: const SettingsView(),
      ),
    ),
  ];
}
