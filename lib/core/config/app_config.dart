/// App-wide runtime config served by `GET general/api/v1/provider/init`.
///
/// The endpoint's `result` has no typed schema in the API spec (it's a bare
/// `object` described only in prose), and the admin settings API stores these
/// values as *strings* — so every field is parsed defensively and falls back
/// to the spec's own documented defaults. A provider whose first launch can't
/// reach the server still gets sane tracking behaviour.
class AppConfig {
  /// Minimum seconds between two GPS pushes — the tracking rate limit.
  final int locationUpdateIntervalSeconds;

  /// Metres the provider must move before a new GPS fix is emitted.
  final int locationUpdateDistanceMeters;

  /// Newest store version; an older install gets a one-time notice, never a
  /// forced update.
  final String? latestVersion;

  const AppConfig({
    this.locationUpdateIntervalSeconds = 30,
    this.locationUpdateDistanceMeters = 50,
    this.latestVersion,
  });

  factory AppConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const AppConfig();
    const defaults = AppConfig();
    return AppConfig(
      locationUpdateIntervalSeconds:
          _asInt(json['location_update_interval_seconds']) ??
          defaults.locationUpdateIntervalSeconds,
      locationUpdateDistanceMeters:
          _asInt(json['location_update_distance_meters']) ??
          defaults.locationUpdateDistanceMeters,
      latestVersion: json['latest_version'] as String?,
    );
  }

  /// Accepts both `30` and `"30"` — the settings table stores values as text,
  /// and the init endpoint isn't documented to normalise them.
  static int? _asInt(dynamic value) => switch (value) {
    final int value => value,
    final num value => value.toInt(),
    final String value => int.tryParse(value),
    _ => null,
  };
}
