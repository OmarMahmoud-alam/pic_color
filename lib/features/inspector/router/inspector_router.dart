import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/inspector/presentation/cubit/contrast_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/highlight_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/palette_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/picker_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/pins_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/tools_cubit.dart';
import 'package:pic_color/features/inspector/presentation/views/inspector_view.dart';
import 'inspector_names.dart';

class InspectorRouter {
  const InspectorRouter._();

  /// Pushed with the [CapturedScreen] as `extra`; pops with `true` for
  /// "capture again". No transition: the frozen frame must appear at once.
  static List<RouteBase> get routes => [
    GoRoute(
      path: InspectorRouterNames.path,
      pageBuilder: (context, state) {
        final screen = state.extra! as CapturedScreen;
        return NoTransitionPage<bool>(
          key: state.pageKey,
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => InspectorCubit(sl(), screen)..load()),
              BlocProvider(create: (_) => PickerCubit(sl(), screen)..load()),
              // Lazy: the palette is computed only once its mode opens.
              BlocProvider(create: (_) => PaletteCubit(sl(), screen)..load()),
              BlocProvider(
                create: (_) => PinsCubit(sl(), sl(), screen)..load(),
              ),
              BlocProvider(create: (_) => HighlightCubit(sl(), screen)),
              BlocProvider(create: (_) => ContrastCubit(sl())),
              BlocProvider(create: (_) => ToolsCubit(sl(), sl(), screen)),
            ],
            child: const InspectorView(),
          ),
        );
      },
    ),
  ];
}
