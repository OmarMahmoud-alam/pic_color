import 'dart:convert';

/// The JWT returned by `POST provider/api/v1/verify` and cached in
/// [SecureStorage].
///
/// The provider guard has no refresh endpoint, so the app can never renew a
/// token — it can only tell whether the one it cached is still worth
/// sending. That check runs on every launch so an expired session lands on
/// login instead of booting into Home and failing on the first request.
class AuthToken {
  const AuthToken({required this.raw, this.expiresAt});

  final String raw;
  final DateTime? expiresAt;

  /// Reads the `exp` claim without verifying the signature — verification is
  /// the server's job. This only avoids a pointless round-trip with a token
  /// already known to be dead. Returns `null` for a missing/blank token.
  static AuthToken? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return AuthToken(raw: raw, expiresAt: _readExpiry(raw));
  }

  /// A token with no readable `exp` counts as usable: rejecting it is the
  /// server's call (401), not something to guess at locally.
  bool get isExpired {
    final expiry = expiresAt;
    if (expiry == null) return false;
    return !expiry.isAfter(DateTime.now().toUtc());
  }

  static DateTime? _readExpiry(String raw) {
    final parts = raw.split('.');
    if (parts.length != 3) return null;
    try {
      // `base64Url.normalize` re-adds the `=` padding JWTs strip.
      final payload = json.decode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      if (payload is! Map<String, dynamic>) return null;
      final exp = payload['exp'];
      if (exp is! num) return null;
      return DateTime.fromMillisecondsSinceEpoch(
        exp.toInt() * 1000,
        isUtc: true,
      );
    } catch (_) {
      // Malformed payload — treat it as opaque and let the server decide.
      return null;
    }
  }
}
