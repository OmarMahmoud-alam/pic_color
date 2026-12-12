import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/library/presentation/cubit/library_cubit.dart';
import 'package:pic_color/features/library/presentation/views/library_view.dart';
import 'library_names.dart';

class LibraryRouter {
  const LibraryRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: LibraryRouterNames.path,
      builder: (context, state) => BlocProvider(
        create: (_) => LibraryCubit(sl())..load(),
        child: const LibraryView(),
      ),
    ),
  ];
}
