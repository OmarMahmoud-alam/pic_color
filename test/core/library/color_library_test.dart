import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/database/app_database.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase database;
  late Directory thumbs;
  late DateTime now;
  late ColorLibraryDataSourceImpl library;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    thumbs = await Directory.systemTemp.createTemp('thumbs');
    now = DateTime(2026, 12, 11, 12);
    library = ColorLibraryDataSourceImpl(
      database,
      thumbnailsDirectory: thumbs.path,
      clock: () => now,
    );
  });

  tearDown(() async {
    await database.close();
    await thumbs.delete(recursive: true);
  });

  const twitter = ArgbColor(0xFF1DA1F2);
  const orange = ArgbColor(0xFFFF6B35);

  Future<SavedColor?> save(ArgbColor color, {String? app, String? label}) =>
      library.saveColor(
        SaveColorRequest(color: color, sourcePackage: app, sourceLabel: label),
      );

  test('the same color from the same app within 10 s is saved once', () async {
    expect(await save(twitter, app: 'com.x'), isNotNull);
    now = now.add(const Duration(seconds: 9));
    expect(await save(twitter, app: 'com.x'), isNull);
    expect(await save(twitter, app: 'com.y'), isNotNull);
    now = now.add(const Duration(seconds: 2));
    expect(await save(twitter, app: 'com.x'), isNotNull);
  });

  test('search: partial hex in any case, app label or note', () async {
    final saved = await save(twitter, label: 'X');
    await save(orange, label: 'Talabat');
    await library.updateNote(UpdateNoteRequest(id: saved!.id, note: 'brand'));

    Future<List<ArgbColor>> find(String query) async => [
      for (final color in await library.colors(ColorsPageRequest(query: query)))
        color.color,
    ];
    expect(await find('#1da'), [twitter]);
    expect(await find('1DA1F2'), [twitter]);
    expect(await find('a1f'), [twitter]);
    expect(await find('talab'), [orange]);
    expect(await find('bran'), [twitter]);
    expect(await find('zzz'), isEmpty);
  });

  test('favorites filter and grouping by app', () async {
    final a = await save(twitter, label: 'b-app');
    await save(orange, label: 'a-app');
    await save(const ArgbColor(0xFF000000));
    await library.setFavorite(SetFavoriteRequest(id: a!.id, isFavorite: true));

    final favorites = await library.colors(
      const ColorsPageRequest(favoritesOnly: true),
    );
    expect(favorites.single.color, twitter);

    final byApp = await library.colors(const ColorsPageRequest());
    expect(byApp.map((color) => color.sourceLabel), ['a-app', 'b-app', null]);
  });

  test('pages of 50', () async {
    for (var i = 0; i < 120; i++) {
      now = now.add(const Duration(minutes: 1));
      await save(ArgbColor(0xFF000000 + i));
    }
    final first = await library.colors(
      const ColorsPageRequest(grouping: LibraryGrouping.date),
    );
    final third = await library.colors(
      const ColorsPageRequest(page: 3, grouping: LibraryGrouping.date),
    );
    expect(first, hasLength(50));
    expect(first.first.color, const ArgbColor(0xFF000000 + 119));
    expect(third, hasLength(20));
  });

  test('delete removes the thumbnail and undo brings both back', () async {
    final saved = await library.saveColor(
      const SaveColorRequest(color: twitter, thumbnailPng: [1, 2, 3]),
    );
    final path = saved!.thumbnailPath!;
    expect(File(path).existsSync(), isTrue);

    final deleted = await library.delete(DeleteColorRequest(saved.id));
    expect(File(path).existsSync(), isFalse);
    expect(await library.recent(const RecentColorsRequest()), isEmpty);

    await library.restore(deleted!);
    expect(File(path).readAsBytesSync(), [1, 2, 3]);
    final back = await library.recent(const RecentColorsRequest());
    expect(back.single.id, saved.id);
  });

  test('history keeps the last 50, newest first', () async {
    for (var i = 0; i < 51; i++) {
      await library.addHistory(AddHistoryRequest(color: ArgbColor(i)));
    }
    final entries = await library.history(const HistoryRequest());
    expect(entries, hasLength(50));
    expect(entries.first.color, const ArgbColor(50));
    expect(entries.last.color, const ArgbColor(1));
  });

  test('the first page of 1000 colors loads well under 300 ms', () async {
    await database.raw.transaction((txn) async {
      for (var i = 0; i < 1000; i++) {
        await txn.insert('colors', {
          'argb': 0xFF000000 + i,
          'hex': i.toRadixString(16).padLeft(6, '0').toUpperCase(),
          'source_label': 'app ${i % 20}',
          'created_at': i,
        });
      }
    });
    final watch = Stopwatch()..start();
    final page = await library.colors(const ColorsPageRequest(query: 'app'));
    watch.stop();
    expect(page, hasLength(50));
    expect(watch.elapsedMilliseconds, lessThan(300));
  });

  test('a palette keeps its swatch order and comes back after undo', () async {
    const swatches = [
      PaletteSwatch(color: twitter, share: 0.6),
      PaletteSwatch(color: orange, share: 0.4),
    ];
    final saved = await library.savePalette(
      const SavePaletteRequest(swatches: swatches, sourceLabel: 'X'),
    );
    final listed = await library.palettes(const PalettesRequest());
    expect(listed.single.swatches, swatches);
    expect(listed.single.sourceLabel, 'X');

    final deleted = await library.deletePalette(DeletePaletteRequest(saved.id));
    expect(await library.palettes(const PalettesRequest()), isEmpty);
    await library.restorePalette(deleted!);
    expect(
      (await library.palettes(const PalettesRequest())).single.swatches,
      swatches,
    );
  });
}
