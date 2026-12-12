import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/overlay_bubble/presentation/cubit/bubble_appearance_cubit.dart';
import 'package:pic_color/features/overlay_bubble/presentation/cubit/overlay_bubble_cubit.dart';
import 'package:pic_color/features/overlay_bubble/presentation/views/overlay_bubble_view.dart';
import 'overlay_bubble_names.dart';

class OverlayBubbleRouter {
  const OverlayBubbleRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: OverlayBubbleRouterNames.path,
      pageBuilder: (context, state) => NoTransitionPage(
        key: state.pageKey,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => OverlayBubbleCubit(sl())..restorePosition(),
            ),
            BlocProvider(create: (_) => BubbleAppearanceCubit(sl())..apply()),
          ],
          child: const OverlayBubbleView(),
        ),
      ),
    ),
  ];
}
