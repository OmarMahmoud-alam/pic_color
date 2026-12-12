import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/export/data/models/requests/export_requests.dart';
import 'package:pic_color/features/export/presentation/cubit/export_cubit.dart';
import 'package:pic_color/features/export/presentation/views/export_view.dart';
import 'export_names.dart';

class ExportRouter {
  const ExportRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: ExportRouterNames.path,
      builder: (context, state) {
        final query = state.uri.queryParameters;
        final seed = int.tryParse(query['seed'] ?? '', radix: 16);
        final request = LoadExportRequest(
          paletteId: int.tryParse(query['palette'] ?? ''),
          collectionId: int.tryParse(query['collection'] ?? ''),
          seed: seed == null ? null : ArgbColor(seed),
        );
        return BlocProvider(
          create: (_) => ExportCubit(sl(), request)..load(),
          child: const ExportView(),
        );
      },
    ),
  ];
}
