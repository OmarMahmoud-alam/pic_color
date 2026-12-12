import 'package:pic_color/features/inspector/data/models/requests/inspector_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';

abstract class InspectorModeLocalDataSource {
  InspectorMode readStart(ReadStartModeRequest request);

  Future<void> save(SaveModeRequest request);
}
