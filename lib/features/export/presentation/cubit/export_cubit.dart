import 'package:logging/logging.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/features/export/data/models/requests/export_requests.dart';
import 'package:pic_color/features/export/domain/entities/export_source.dart';
import 'package:pic_color/features/export/domain/repositories/export_repository.dart';
import 'package:pic_color/translate/locale_keys.dart';

part 'export_state.dart';

/// Exports a palette, a collection or a seed scheme (F15, F16, F20).
class ExportCubit extends SafeCubit<ExportState> {
  ExportCubit(this._repository, this._request) : super(const ExportState());

  static final Logger _logger = Logger('ExportCubit');

  final ExportRepository _repository;
  final LoadExportRequest _request;

  Future<void> load() async {
    final result = await _repository.load(_request);
    result.fold(
      onSuccess: (source) => emit(
        state.copyWith(
          status: source == null ? ExportStatus.missing : ExportStatus.ready,
          source: source,
        ),
      ),
      onFailure: (failure) {
        _logger.warning('Export load failed: ${failure.message}');
        emit(state.copyWith(status: ExportStatus.missing));
      },
    );
  }

  void setTarget(ExportTarget target) => emit(state.copyWith(target: target));

  void setDark({required bool dark}) => emit(state.copyWith(dark: dark));

  /// Gives [role] to color [index] (F15: the user can swap roles).
  void assign(int index, ThemeRole? role) {
    final source = state.source;
    if (source == null || !state.canEditRoles) return;
    emit(
      state.copyWith(
        source: ExportSource(palette: source.palette.assign(index, role)),
      ),
    );
  }

  Future<void> copy() async {
    final text = state.text;
    if (text == null) return;
    final result = await _repository.copy(CopyExportRequest(text));
    result.fold(
      onSuccess: (_) => _notify(ExportNotice.copied),
      onFailure: (failure) {
        _logger.warning('Copy failed: ${failure.message}');
        _notify(ExportNotice.failed);
      },
    );
  }

  Future<void> share() async {
    final palette = state.palette;
    if (palette == null) return;
    final text = state.text;
    final result = switch (state.target.kind) {
      ExportKind.text when text != null => await _repository.shareText(
        ShareExportTextRequest(text),
      ),
      ExportKind.ase => await _repository.shareAse(
        ShareExportAseRequest(palette),
      ),
      _ => await _repository.shareImage(ShareExportImageRequest(palette)),
    };
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) {
        _logger.warning('Share failed: ${failure.message}');
        _notify(ExportNotice.failed);
      },
    );
  }

  void _notify(ExportNotice notice) =>
      emit(state.copyWith(notice: notice, noticeId: state.noticeId + 1));
}
