import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/collections/presentation/cubit/collection_cubit.dart';
import 'package:pic_color/features/collections/presentation/cubit/collection_picker_cubit.dart';
import 'package:pic_color/features/collections/presentation/cubit/collections_cubit.dart';
import 'package:pic_color/features/collections/presentation/views/collection_picker_view.dart';
import 'package:pic_color/features/collections/presentation/views/collection_view.dart';
import 'package:pic_color/features/collections/presentation/views/collections_view.dart';
import 'collections_names.dart';

class CollectionsRouter {
  const CollectionsRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: CollectionsRouterNames.path,
      builder: (context, state) => BlocProvider(
        create: (_) => CollectionsCubit(sl())..load(),
        child: const CollectionsView(),
      ),
      routes: [
        GoRoute(
          path: 'assign/:color',
          builder: (context, state) => BlocProvider(
            create: (_) => CollectionPickerCubit(
              sl(),
              int.parse(state.pathParameters['color']!),
            )..load(),
            child: const CollectionPickerView(),
          ),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => BlocProvider(
            create: (_) =>
                CollectionCubit(sl(), int.parse(state.pathParameters['id']!))
                  ..load(),
            child: const CollectionView(),
          ),
        ),
      ],
    ),
  ];
}
