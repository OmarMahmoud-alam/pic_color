import 'package:flutter/services.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/settings/settings_local_data_source.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/core/utils/merge_streams.dart';
import 'package:pic_color/features/collections/data/models/requests/collection_screen_requests.dart';
import 'package:pic_color/features/collections/domain/repositories/collections_repository.dart';

class CollectionsRepositoryImpl implements CollectionsRepository {
  CollectionsRepositoryImpl(
    this._collections,
    this._library,
    this._settings,
    this._bridge,
  );

  final CollectionsDataSource _collections;
  final ColorLibraryDataSource _library;
  final SettingsLocalDataSource _settings;
  final OverlayBridge _bridge;

  @override
  Stream<void> get changes => mergeStreams([
    _collections.changes,
    _library.changes,
    _bridge.libraryChanges,
  ]);

  @override
  Future<ApiResult<List<ColorCollection>>> collections(
    CollectionsRequest request,
  ) => ErrorHandler.guard(() => _collections.collections(request));

  @override
  Future<ApiResult<ColorCollection?>> collection(
    CollectionColorsRequest request,
  ) => ErrorHandler.guard(() => _collections.collection(request));

  @override
  Future<ApiResult<ColorCollection?>> create(CreateCollectionRequest request) =>
      ErrorHandler.guard(() => _collections.create(request));

  @override
  Future<ApiResult<void>> rename(RenameCollectionRequest request) =>
      ErrorHandler.guard(() => _collections.rename(request));

  @override
  Future<ApiResult<void>> delete(DeleteCollectionRequest request) =>
      ErrorHandler.guard(() => _collections.delete(request));

  @override
  Future<ApiResult<void>> reorder(ReorderCollectionsRequest request) =>
      ErrorHandler.guard(() => _collections.reorder(request));

  @override
  Future<ApiResult<List<SavedColor>>> colors(CollectionColorsRequest request) =>
      ErrorHandler.guard(() => _collections.colors(request));

  @override
  Future<ApiResult<Set<int>>> collectionsOf(
    CollectionsOfColorRequest request,
  ) => ErrorHandler.guard(() => _collections.collectionsOf(request));

  @override
  Future<ApiResult<void>> setCollectionsOf(
    SetColorCollectionsRequest request,
  ) => ErrorHandler.guard(() => _collections.setCollectionsOf(request));

  @override
  Future<ApiResult<void>> remove(RemoveFromCollectionRequest request) =>
      ErrorHandler.guard(() => _collections.remove(request));

  @override
  Future<ApiResult<ColorFormat>> format(ReadCollectionsFormatRequest request) =>
      ErrorHandler.guard(
        () async => _settings.read(const ReadSettingsRequest()).format,
      );

  @override
  Future<ApiResult<void>> copy(CopyCollectionColorRequest request) =>
      ErrorHandler.guard(
        () => Clipboard.setData(ClipboardData(text: request.text)),
      );
}
