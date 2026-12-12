import 'package:pic_color/core/cache/local_storage.dart';
import 'permissions_local_data_source.dart';

class PermissionsLocalDataSourceImpl implements PermissionsLocalDataSource {
  PermissionsLocalDataSourceImpl(this._storage);

  static const String _key = 'permissions.completed';
  final LocalStorage _storage;

  @override
  bool isCompleted() => _storage.readString(_key) == 'true';

  @override
  Future<void> markCompleted() => _storage.writeString(_key, 'true');
}
