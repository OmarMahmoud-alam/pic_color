import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/overlay_bubble/data/data_sources/bubble_position_local_data_source.dart';
import 'package:pic_color/features/overlay_bubble/data/data_sources/bubble_position_local_data_source_impl.dart';
import 'package:pic_color/features/overlay_bubble/data/repositories/bubble_appearance_repository_impl.dart';
import 'package:pic_color/features/overlay_bubble/data/repositories/overlay_bubble_repository_impl.dart';
import 'package:pic_color/features/overlay_bubble/domain/repositories/bubble_appearance_repository.dart';
import 'package:pic_color/features/overlay_bubble/domain/repositories/overlay_bubble_repository.dart';

/// Overlay engine only (see `overlay_locator.dart`).
class OverlayBubbleDI {
  const OverlayBubbleDI._();

  static void setup() {
    sl.registerLazySingleton<BubblePositionLocalDataSource>(
      () => BubblePositionLocalDataSourceImpl(sl()),
    );
    sl.registerLazySingleton<OverlayBubbleRepository>(
      () => OverlayBubbleRepositoryImpl(sl(), sl(), sl(), sl()),
    );
    sl.registerLazySingleton<BubbleAppearanceRepository>(
      () => BubbleAppearanceRepositoryImpl(sl(), sl(), sl(), sl()),
    );
  }
}
