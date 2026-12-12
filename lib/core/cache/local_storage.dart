import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Plain (unencrypted) on-device key/value storage, for data that is a
/// convenience rather than a secret — today the chat threads the app draws
/// before its first network read returns.
///
/// Deliberately separate from [SecureStorage]: the session token belongs in
/// the keychain/keystore, but reading it costs an async platform round-trip,
/// and a screen that must paint cached content in its *first frame* cannot
/// await one. This wrapper is initialized once during DI, after which every
/// read is synchronous and in-memory.
class LocalStorage {
  LocalStorage(this._preferences);

  final SharedPreferences _preferences;

  static final Logger _logger = Logger('LocalStorage');

  /// Loads the backing store. Call once from the service locator, before
  /// anything reads from it.
  static Future<LocalStorage> ensureInitialized() async =>
      LocalStorage(await SharedPreferences.getInstance());

  /// Reads a previously written list of JSON objects. Returns an empty list
  /// for a missing key *and* for anything that no longer parses — a cache is
  /// never worth throwing over, and a shape that changed between app versions
  /// simply reads as "nothing cached yet".
  List<Map<String, dynamic>> readJsonList(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((entry) => Map<String, dynamic>.from(entry))
          .toList();
    } catch (error, stackTrace) {
      _logger.warning('Unreadable cache entry "$key".', error, stackTrace);
      return const [];
    }
  }

  Future<void> writeJsonList(String key, List<Map<String, dynamic>> value) =>
      _preferences.setString(key, jsonEncode(value));

  String? readString(String key) => _preferences.getString(key);

  Future<void> writeString(String key, String value) =>
      _preferences.setString(key, value);

  Future<void> remove(String key) => _preferences.remove(key);

  bool? readBool(String key) => _preferences.getBool(key);

  Future<void> writeBool(String key, {required bool value}) =>
      _preferences.setBool(key, value);

  int? readInt(String key) => _preferences.getInt(key);

  Future<void> writeInt(String key, int value) =>
      _preferences.setInt(key, value);

  /// Re-reads the store from disk: the other engine wrote to it
  /// (docs/DATA.md §3, `settingsChanged`).
  Future<void> reload() => _preferences.reload();

  /// Drops every key under [prefix] — how a feature wipes its own cache on
  /// sign-out without knowing which individual keys it wrote.
  Future<void> removeWithPrefix(String prefix) async {
    final keys = _preferences
        .getKeys()
        .where((key) => key.startsWith(prefix))
        .toList();
    for (final key in keys) {
      await _preferences.remove(key);
    }
  }
}
