import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/color_details/presentation/cubit/color_details_cubit.dart';
import 'package:pic_color/features/color_details/presentation/views/color_details_view.dart';
import 'color_details_names.dart';

class ColorDetailsRouter {
  const ColorDetailsRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: ColorDetailsRouterNames.path,
      builder: (context, state) {
        final color = ColorDetailsRouterNames.parse(
          state.pathParameters['argb'],
        );
        if (color == null) return const SizedBox.shrink();
        return BlocProvider(
          create: (_) => ColorDetailsCubit(sl(), color)..load(),
          child: const ColorDetailsView(),
        );
      },
    ),
  ];
}
