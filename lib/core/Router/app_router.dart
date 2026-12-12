import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/Router/main_shell_view.dart';
import 'package:pic_color/features/camera_pick/router/camera_pick_router.dart';
import 'package:pic_color/features/theme_diff/router/theme_diff_router.dart';
import 'package:pic_color/features/inspector/router/inspector_router.dart';
import 'package:pic_color/features/home/router/home_router.dart';
import 'package:pic_color/features/library/router/library_router.dart';
import 'package:pic_color/features/settings/router/settings_router.dart';
import 'package:pic_color/features/color_details/router/color_details_router.dart';
import 'package:pic_color/features/collections/router/collections_router.dart';
import 'package:pic_color/features/export/router/export_router.dart';
import 'package:pic_color/features/intro/onboarding/router/onboarding_router.dart';
import 'package:pic_color/features/intro/splash/router/splash_names.dart';
import 'package:pic_color/features/intro/splash/router/splash_router.dart';
import 'package:pic_color/features/permissions/router/permissions_router.dart';

/// Combines every feature's routes into a single [GoRouter]. Each feature
/// owns its own route builder — this file only aggregates them.
///
/// Adding a feature = one import + one `...FeatureRouter.routes` line below.
class AppRouter {
  const AppRouter._();

  /// Root navigator key — the one place to get a [BuildContext] outside the
  /// widget tree (dialogs from services, `LocalizationHelper.tr`).
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: SplashRouterNames.path,
    routes: [
      ...SplashRouter.routes,
      ...OnboardingRouter.routes,
      ...PermissionsRouter.routes,
      ...ColorDetailsRouter.routes,
      ...ExportRouter.routes,
      ...CollectionsRouter.routes,
      ...InspectorRouter.routes,
      ...ThemeDiffRouter.routes,
      ...CameraPickRouter.routes,
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShellView(shell: shell),
        branches: [
          StatefulShellBranch(routes: HomeRouter.routes),
          StatefulShellBranch(routes: LibraryRouter.routes),
          StatefulShellBranch(routes: SettingsRouter.routes),
        ],
      ),
    ],
  );
}
