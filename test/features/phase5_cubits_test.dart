import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/color_details/data/models/requests/color_details_requests.dart';
import 'package:pic_color/features/color_details/domain/entities/color_details.dart';
import 'package:pic_color/features/color_details/domain/repositories/color_details_repository.dart';
import 'package:pic_color/features/color_details/presentation/cubit/color_details_cubit.dart';
import 'package:pic_color/features/export/data/models/requests/export_requests.dart';
import 'package:pic_color/features/export/domain/entities/export_source.dart';
import 'package:pic_color/features/export/domain/repositories/export_repository.dart';
import 'package:pic_color/features/export/presentation/cubit/export_cubit.dart';
import 'package:pic_color/translate/locale_keys.dart';

class _FakeDetails implements ColorDetailsRepository {
  final copied = <String>[];

  @override
  Future<ApiResult<ColorDetails>> details(
    LoadColorDetailsRequest request,
  ) async => ApiSuccess(ColorDetails.of(request.color));

  @override
  Future<ApiResult<ColorFormat>> format(
    ReadDetailsFormatRequest request,
  ) async => const ApiSuccess(ColorFormat.rgb);

  @override
  Future<ApiResult<List<ArgbColor>>> compareChoices(
    CompareChoicesRequest request,
  ) async => const ApiSuccess([ArgbColor(0xFF1E88E5), ArgbColor(0xFF1E89E5)]);

  @override
  Future<ApiResult<void>> copy(CopyDetailRequest request) async {
    copied.add(request.text);
    return const ApiSuccess(null);
  }
}

class _FakeExport implements ExportRepository {
  final copied = <String>[];
  final shared = <String>[];
  var images = 0;

  @override
  Future<ApiResult<ExportSource?>> load(LoadExportRequest request) async {
    if (request.paletteId == 404) return const ApiSuccess(null);
    return ApiSuccess(
      ExportSource(
        palette: ExportPalette.withRoles(
          name: 'Test',
          entries: const [
            ExportEntry(color: ArgbColor(0xFFF5F8FA), share: 0.7),
            ExportEntry(color: ArgbColor(0xFF1DA1F2), share: 0.2),
            ExportEntry(color: ArgbColor(0xFF14171A), share: 0.1),
          ],
        ),
      ),
    );
  }

  @override
  Future<ApiResult<void>> copy(CopyExportRequest request) async {
    copied.add(request.text);
    return const ApiSuccess(null);
  }

  @override
  Future<ApiResult<void>> shareText(ShareExportTextRequest request) async {
    shared.add(request.text);
    return const ApiSuccess(null);
  }

  @override
  Future<ApiResult<void>> shareImage(ShareExportImageRequest request) async {
    images++;
    return const ApiSuccess(null);
  }

  final List<ExportPalette> ases = [];

  @override
  Future<ApiResult<void>> shareAse(ShareExportAseRequest request) async {
    ases.add(request.palette);
    return const ApiSuccess(null);
  }
}

void main() {
  test(
    'details: load, name, formats in the user order, copy, compare',
    () async {
      final repo = _FakeDetails();
      final cubit = ColorDetailsCubit(repo, const ArgbColor(0xFF1E88E5));
      await cubit.load();
      final state = cubit.state;
      expect(state.details, isNotNull);
      expect(state.hueKey, LocaleKeys.colorHueBlue);
      expect(state.formats.first.$1, 'RGB');
      expect(state.choices, [const ArgbColor(0xFF1E89E5)]);

      await cubit.copy('#1E88E5');
      expect(repo.copied, ['#1E88E5']);
      expect(cubit.state.copyId, 1);

      cubit.compareHex('zz');
      expect(cubit.state.compareInvalid, isTrue);
      expect(cubit.state.compare, isNull);
      cubit.compareWith(const ArgbColor(0xFF1E89E5));
      expect(cubit.state.matchKey, LocaleKeys.detailsSame);
      cubit.compareHex('#E53935');
      expect(cubit.state.matchKey, LocaleKeys.detailsDifferent);
      cubit.compareHex('');
      expect(cubit.state.compare, isNull);

      cubit.setSeedDark(dark: true);
      expect(cubit.state.seedRoles, state.details!.seed.dark);
      await cubit.close();
    },
  );

  test('export: roles, formats, copy and share text or image', () async {
    final repo = _FakeExport();
    final cubit = ExportCubit(repo, const LoadExportRequest(paletteId: 1));
    await cubit.load();
    expect(cubit.state.status, ExportStatus.ready);
    expect(cubit.state.names, ['surface', 'primary', 'secondary']);
    expect(cubit.state.text, contains('ColorScheme.light('));

    cubit.assign(2, ThemeRole.primary);
    expect(cubit.state.names, ['surface', 'extra1', 'primary']);

    cubit.setTarget(const ExportTarget.text(ExportFormat.css));
    await cubit.copy();
    expect(repo.copied.single, contains('--pc-extra1: #1DA1F2;'));
    expect(cubit.state.noticeKey, LocaleKeys.exportCopied);
    await cubit.share();
    expect(repo.shared, hasLength(1));

    cubit.setTarget(const ExportTarget.image());
    expect(cubit.state.text, isNull);
    await cubit.share();
    expect(repo.images, 1);

    // F33: .ase is shared, not copied.
    cubit.setTarget(const ExportTarget.ase());
    expect(cubit.state.target.isText, isFalse);
    await cubit.share();
    expect(repo.ases, hasLength(1));

    // F35: the dark version goes out with the same roles.
    cubit
      ..setDark(dark: true)
      ..setTarget(const ExportTarget.text(ExportFormat.flutter));
    expect(cubit.state.text, contains('ColorScheme.dark('));
    expect(cubit.state.names, ['surface', 'extra1', 'primary']);
    expect(cubit.state.moodKeys, hasLength(3));
    await cubit.close();
  });

  test('export: a deleted palette shows missing', () async {
    final cubit = ExportCubit(
      _FakeExport(),
      const LoadExportRequest(paletteId: 404),
    );
    await cubit.load();
    expect(cubit.state.status, ExportStatus.missing);
    await cubit.close();
  });
}
