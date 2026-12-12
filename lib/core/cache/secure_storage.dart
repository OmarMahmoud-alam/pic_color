import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thin wrapper around encrypted local storage for session data (auth token,
/// guest flag). The only place in the app allowed to touch this storage is a
/// feature's data layer (repository/data source) — never the cubit or UI
/// directly.
class SecureStorage {
  SecureStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth_token';
  static const _guestKey = 'is_guest';
  static const _onboardingSeenKey = 'onboarding_seen';

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  /// Drops auth state only. The onboarding flag deliberately survives:
  /// signing out (or having a session expire) must not walk the user through
  /// onboarding a second time — use [clear] only to wipe the device fully.
  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _guestKey);
  }

  Future<void> saveGuestFlag() => _storage.write(key: _guestKey, value: 'true');

  Future<bool> isGuest() async =>
      (await _storage.read(key: _guestKey)) == 'true';

  Future<void> saveOnboardingSeen() =>
      _storage.write(key: _onboardingSeenKey, value: 'true');

  Future<bool> isOnboardingSeen() async =>
      (await _storage.read(key: _onboardingSeenKey)) == 'true';

  Future<void> clear() => _storage.deleteAll();
}
