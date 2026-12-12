import 'package:go_router/go_router.dart';

import 'package:pic_color/features/inspector/router/inspector_router.dart';
import 'package:pic_color/features/overlay_bubble/router/overlay_bubble_names.dart';
import 'package:pic_color/features/overlay_bubble/router/overlay_bubble_router.dart';

/// Routes of the overlay engine: the bubble, and the inspector over it.
class OverlayRouter {
  const OverlayRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: OverlayBubbleRouterNames.path,
    routes: [...OverlayBubbleRouter.routes, ...InspectorRouter.routes],
  );
}
