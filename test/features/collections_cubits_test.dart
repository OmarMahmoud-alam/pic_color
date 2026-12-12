import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/database/app_database.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/collections/data/models/requests/collection_screen_requests.dart';
import 'package:pic_color/features/collections/domain/repositories/collections_repository.dart';
import 'package:pic_color/features/collections/presentation/cubit/collection_cubit.dart';
import 'package:pic_color/features/collections/presentation/cubit/collection_picker_cubit.dart';
import 'package:pic_color/features/collections/presentation/cubit/collections_cubit.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Real SQLite underneath; only clipboard and settings are faked.
class _Repository implements CollectionsRepository {
  _Repository(this.data);

  final CollectionsDataSourceImpl data;
  final List<String> copied = [];

  Future<ApiResult<T>> _ok<T>(Future<T> value) async => ApiSuccess(await value);

  @override
  Stream<void> get changes => data.changes;

  @override
  Future<ApiResult<List<ColorCollection>>> collections(r) =>
      _ok(data.collections(r));

  @override
  Future<ApiResult<ColorCollection?>> collection(r) => _ok(data.collection(r));

  @override
  Future<ApiResult<ColorCollection?>> create(r) => _ok(data.create(r));

  @override
  Future<ApiResult<void>> rename(r) => _ok(data.rename(r));

  @override
  Future<ApiResult<void>> delete(r) => _ok(data.delete(r));

  @override
  Future<ApiResult<void>> reorder(r) => _ok(data.reorder(r));

  @override
  Future<ApiResult<List<SavedColor>>> colors(r) => _ok(data.colors(r));

  @override
  Future<ApiResult<Set<int>>> collectionsOf(r) => _ok(data.collectionsOf(r));

  @override
  Future<ApiResult<void>> setCollectionsOf(r) => _ok(data.setCollectionsOf(r));

  @override
  Future<ApiResult<void>> remove(r) => _ok(data.remove(r));

  @override
  Future<ApiResult<ColorFormat>> format(ReadCollectionsFormatRequest r) =>
      _ok(Future.value(ColorFormat.hex));

  @override
  Future<ApiResult<void>> copy(CopyCollectionColorRequest r) async {
    copied.add(r.text);
    return const ApiSuccess(null);
  }
}

void main() {
  late AppDatabase database;
  late ColorLibraryDataSourceImpl library;
  late _Repository repository;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    library = ColorLibraryDataSourceImpl(
      database,
      thumbnailsDirectory: '/nonexistent',
    );
    repository = _Repository(CollectionsDataSourceImpl(database));
  });

  tearDown(() => database.close());

  /// Lets the reload started by the change stream finish (SQLite via ffi).
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 100));

  test('list: create, reorder, rename, delete', () async {
    final cubit = CollectionsCubit(repository);
    await cubit.load();
    expect(cubit.state.isEmpty, isTrue);
    await cubit.create('A');
    await cubit.create('B');
    await cubit.create('C');
    await settle();
    expect([for (final c in cubit.state.collections) c.name], ['A', 'B', 'C']);

    await cubit.reorder(2, 0);
    await settle();
    expect([for (final c in cubit.state.collections) c.name], ['C', 'A', 'B']);

    await cubit.rename(cubit.state.collections[1], 'A2');
    await cubit.delete(cubit.state.collections.last);
    await settle();
    expect([for (final c in cubit.state.collections) c.name], ['C', 'A2']);
    await cubit.close();
  });

  test('picker puts a color in several; collection screen copies, removes, '
      'and leaves when deleted', () async {
    final red = (await library.saveColor(
      const SaveColorRequest(color: ArgbColor(0xFFE53935)),
    ))!;
    final a = (await repository.data.create(
      const CreateCollectionRequest('A'),
    ))!;

    final picker = CollectionPickerCubit(repository, red.id);
    await picker.load();
    picker.toggle(picker.state.collections.single);
    await picker.create('B');
    expect(picker.state.selected, hasLength(2));
    await picker.save();
    expect(picker.state.saved, isTrue);
    expect(
      await repository.data.collectionsOf(CollectionsOfColorRequest(red.id)),
      hasLength(2),
    );

    final screen = CollectionCubit(repository, a.id);
    await screen.load();
    expect(screen.state.name, 'A');
    await screen.copy(screen.state.colors.single);
    expect(repository.copied, ['#E53935']);
    expect(screen.state.notice, CollectionNotice.copied);

    await screen.remove(screen.state.colors.single);
    await settle();
    expect(screen.state.isEmpty, isTrue);

    await screen.delete();
    await settle();
    expect(screen.state.gone, isTrue);
    await picker.close();
    await screen.close();
  });
}
