/// Build-time environment, injected from `.env` with
/// `flutter run --dart-define-from-file=.env`.
///
/// Every value is a `const` read through `String.fromEnvironment`, so it is
/// baked into the binary at compile time: nothing is read from disk at
/// runtime and no `.env` file ships inside the app bundle. Defaults keep the
/// app buildable with no `.env` at all (plain `flutter run`).
///
/// Add a variable = one line in `.env.example`, one getter here.
abstract final class Env {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://example.com/',
  );

  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Pic Color',
  );

  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );

  static const String sentryDsn = String.fromEnvironment('SENTRY_DSN');

  static bool get isDev => appEnv == 'dev';
  static bool get isStaging => appEnv == 'staging';
  static bool get isProd => appEnv == 'prod';
}
