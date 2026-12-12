import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/inspector/data/data_sources/inspector_mode_local_data_source.dart';
import 'package:pic_color/features/inspector/data/data_sources/inspector_mode_local_data_source_impl.dart';
import 'package:pic_color/features/inspector/data/repositories/highlight_repository_impl.dart';
import 'package:pic_color/features/inspector/data/repositories/inspector_repository_impl.dart';
import 'package:pic_color/features/inspector/data/repositories/palette_repository_impl.dart';
import 'package:pic_color/features/inspector/data/repositories/picker_repository_impl.dart';
import 'package:pic_color/features/inspector/data/repositories/pins_repository_impl.dart';
import 'package:pic_color/features/inspector/data/repositories/tools_repository_impl.dart';
import 'package:pic_color/features/inspector/domain/repositories/highlight_repository.dart';
import 'package:pic_color/features/inspector/domain/repositories/pins_repository.dart';
import 'package:pic_color/features/inspector/domain/repositories/tools_repository.dart';
import 'package:pic_color/features/inspector/domain/repositories/inspector_repository.dart';
import 'package:pic_color/features/inspector/domain/repositories/palette_repository.dart';
import 'package:pic_color/features/inspector/domain/repositories/picker_repository.dart';

/// Both engines: the overlay (screen captures) and the main app (gallery
/// photos, F27).
class InspectorDI {
  const InspectorDI._();

  static void setup() {
    sl.registerLazySingleton<InspectorModeLocalDataSource>(
      () => InspectorModeLocalDataSourceImpl(sl()),
    );
    sl.registerLazySingleton<InspectorRepository>(
      () => InspectorRepositoryImpl(sl(), sl(), sl()),
    );
    sl.registerLazySingleton<PickerRepository>(
      () => PickerRepositoryImpl(sl(), sl(), sl(), sl(), sl()),
    );
    sl.registerLazySingleton<PaletteRepository>(
      () => PaletteRepositoryImpl(sl(), sl(), sl(), sl()),
    );
    sl.registerLazySingleton<PinsRepository>(() => PinsRepositoryImpl(sl()));
    sl.registerLazySingleton<HighlightRepository>(HighlightRepositoryImpl.new);
    sl.registerLazySingleton<ToolsRepository>(ToolsRepositoryImpl.new);
  }
}
