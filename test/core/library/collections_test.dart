import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/database/app_database.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase database;
  late ColorLibraryDataSourceImpl library;
  late CollectionsDataSourceImpl collections;
  var now = DateTime(2026, 12, 12, 10);

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    library = ColorLibraryDataSourceImpl(
      database,
      thumbnailsDirectory: '/nonexistent',
      clock: () => now,
    );
    collections = CollectionsDataSourceImpl(database, clock: () => now);
  });

  tearDown(() => database.close());

  Future<SavedColor> save(int argb) async {
    now = now.add(const Duration(minutes: 1));
    return (await library.saveColor(SaveColorRequest(color: ArgbColor(argb))))!;
  }

  test('create, order, rename, reorder, delete keeps the colors', () async {
    expect(
      await collections.create(const CreateCollectionRequest('  ')),
      isNull,
    );
    final brand = (await collections.create(
      const CreateCollectionRequest('Brand'),
    ))!;
    final ui = (await collections.create(
      const CreateCollectionRequest(' UI '),
    ))!;
    expect(ui.name, 'UI');
    expect(
      [
        for (final c in await collections.collections(
          const CollectionsRequest(),
        ))
          c.name,
      ],
      ['Brand', 'UI'],
    );

    await collections.reorder(ReorderCollectionsRequest([ui.id, brand.id]));
    await collections.rename(RenameCollectionRequest(brand.id, 'Brand 2'));
    expect(
      [
        for (final c in await collections.collections(
          const CollectionsRequest(),
        ))
          c.name,
      ],
      ['UI', 'Brand 2'],
    );

    final red = await save(0xFFE53935);
    await collections.setCollectionsOf(
      SetColorCollectionsRequest(red.id, {brand.id}),
    );
    await collections.delete(DeleteCollectionRequest(brand.id));
    expect(
      await collections.collectionsOf(CollectionsOfColorRequest(red.id)),
      isEmpty,
    );
    expect(await library.recent(const RecentColorsRequest()), hasLength(1));
  });

  test('a color in many collections; counts, previews, removal', () async {
    final a = (await collections.create(const CreateCollectionRequest('A')))!;
    final b = (await collections.create(const CreateCollectionRequest('B')))!;
    final red = await save(0xFFE53935);
    final blue = await save(0xFF1E88E5);

    await collections.setCollectionsOf(
      SetColorCollectionsRequest(red.id, {a.id, b.id}),
    );
    now = now.add(const Duration(minutes: 1));
    await collections.setCollectionsOf(
      SetColorCollectionsRequest(blue.id, {a.id}),
    );
    expect(await collections.collectionsOf(CollectionsOfColorRequest(red.id)), {
      a.id,
      b.id,
    });

    final list = await collections.collections(const CollectionsRequest());
    expect(list.first.colorCount, 2);
    expect(list.first.preview, const [
      ArgbColor(0xFF1E88E5),
      ArgbColor(0xFFE53935),
    ]);
    expect(list.last.colorCount, 1);

    await collections.setCollectionsOf(
      SetColorCollectionsRequest(red.id, {b.id}),
    );
    expect(
      [
        for (final c in await collections.colors(CollectionColorsRequest(a.id)))
          c.color,
      ],
      const [ArgbColor(0xFF1E88E5)],
    );
    await collections.remove(RemoveFromCollectionRequest(b.id, red.id));
    expect(
      (await collections.collection(CollectionColorsRequest(b.id)))!.colorCount,
      0,
    );

    // Deleting the color from the library takes it out of collections.
    await library.delete(DeleteColorRequest(blue.id));
    expect(await collections.colors(CollectionColorsRequest(a.id)), isEmpty);
  });
}
