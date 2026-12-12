import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/theme_diff/data/models/requests/theme_diff_requests.dart';
import 'package:pic_color/features/theme_diff/presentation/cubit/theme_diff_cubit.dart';
import 'package:pic_color/features/theme_diff/presentation/views/theme_diff_view.dart';
import 'theme_diff_names.dart';

class ThemeDiffRouter {
  const ThemeDiffRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: ThemeDiffRouterNames.path,
      builder: (context, state) => BlocProvider(
        create: (_) => ThemeDiffCubit(
          sl(),
          LoadThemeDiffRequest(int.parse(state.pathParameters['id']!)),
        )..load(),
        child: const ThemeDiffView(),
      ),
    ),
  ];
}
