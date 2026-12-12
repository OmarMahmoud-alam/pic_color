import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/database/app_database.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/theme_diff/data/models/requests/theme_diff_requests.dart';
import 'package:pic_color/features/theme_diff/domain/entities/theme_diff_source.dart';
import 'package:pic_color/features/theme_diff/domain/repositories/theme_diff_repository.dart';
import 'package:pic_color/features/theme_diff/presentation/cubit/theme_diff_cubit.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

SavedPalette _palette(int id, String version, int day, List<int> colors) =>
    SavedPalette(
      id: id,
      sourcePackage: 'com.example',
      sourceLabel: 'Example',
      sourceVersion: version,
      createdAt: DateTime(2026, 12, day),
      swatches: [
        for (final c in colors) PaletteSwatch(color: ArgbColor(c), share: 1),
      ],
    );

class _FakeRepo implements ThemeDiffRepository {
  _FakeRepo(this.source);

  final ThemeDiffSource? source;

  @override
  Future<ApiResult<ThemeDiffSource?>> load(
    LoadThemeDiffRequest request,
  ) async => ApiResult.success(source);
}

void main() {
  test('diff pairs closest first: same, changed, added, removed', () {
    final entries = PaletteDiff.between(
      const [
        ArgbColor(0xFFFFFFFF), // stays
        ArgbColor(0xFF1D9DF2), // slightly bluer
        ArgbColor(0xFF00FF00), // gone
      ],
      const [
        ArgbColor(0xFFFEFEFE),
        ArgbColor(0xFF1877F2),
        ArgbColor(0xFFE0245E), // new
      ],
    );
    final kinds = [for (final e in entries) e.kind];
    expect(kinds, [
      DiffKind.changed,
      DiffKind.added,
      DiffKind.removed,
      DiffKind.same,
    ]);
    expect(entries.first.after, const ArgbColor(0xFF1877F2));
    expect(entries.first.deltaE, inInclusiveRange(2.3, 20));
  });

  test('cubit compares older → newer and switches version', () async {
    final v2 = _palette(2, '2.0', 10, [0xFFFFFFFF, 0xFF1877F2]);
    final v1 = _palette(1, '1.0', 1, [0xFFFFFFFF, 0xFF1D9DF2]);
    final v0 = _palette(0, '0.9', 1, [0xFFFFFFFF]);
    final cubit = ThemeDiffCubit(
      _FakeRepo(ThemeDiffSource(palette: v2, others: [v1, v0])),
      const LoadThemeDiffRequest(2),
    );
    await cubit.load();
    expect(cubit.state.otherId, 1);
    expect(cubit.state.ordered!.$1.sourceVersion, '1.0');
    expect(cubit.state.countOf(DiffKind.changed), 1);
    cubit.select(0);
    expect(cubit.state.countOf(DiffKind.added), 1);
    await cubit.close();

    final missing = ThemeDiffCubit(
      _FakeRepo(null),
      const LoadThemeDiffRequest(9),
    );
    await missing.load();
    expect(missing.state.status, ThemeDiffStatus.missing);
    await missing.close();
  });

  test('a v1 database gains source_version and keeps its palettes', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('pic_color_db');
    final path = '${dir.path}/v1.db';
    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE palettes (id INTEGER PRIMARY KEY, name TEXT NOT NULL, '
          'source_package TEXT, source_label TEXT, '
          'is_favorite INTEGER NOT NULL DEFAULT 0, thumbnail_path TEXT, '
          'created_at INTEGER NOT NULL)',
        ),
      ),
    );
    await v1.insert('palettes', {'name': 'old', 'created_at': 1});
    await v1.close();

    final upgraded = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: path,
    );
    final rows = await upgraded.raw.query('palettes');
    expect(rows.single['name'], 'old');
    expect(rows.single.containsKey('source_version'), isTrue);
    await upgraded.close();
    await dir.delete(recursive: true);
  });
}
