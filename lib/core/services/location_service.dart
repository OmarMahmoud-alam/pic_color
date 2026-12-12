// DISABLED: location support is switched off in flutter_core.
// To re-enable: uncomment this file, restore geolocator/geocoding/
// flutter_map/latlong2 in pubspec.yaml, and uncomment the registrations
// in core/locator/service_locator.dart.

// import 'dart:io';
//
// import 'package:pic_color/translate/translate.dart';
// import 'package:geolocator/geolocator.dart';
//
// /// Wraps device location service/permission checks and GPS reads. The only
// /// place `geolocator` is touched — callers depend on this abstraction.
// abstract class LocationService {
//   /// Whether the device's location service (GPS) is turned on at all.
//   Future<bool> isServiceEnabled();
//
//   /// Whether location service is turned on and permission is currently granted.
//   Future<bool> hasPermission();
//
//   /// Requests location permission if not already granted, returning whether
//   /// the app can now access the device's location.
//   Future<bool> requestPermission();
//
//   /// Opens the device app settings so the user can grant location permissions.
//   Future<bool> openAppSettings();
//
//   /// Opens the system location settings so the user can enable location services.
//   Future<bool> openLocationSettings();
//
//   /// Reads the device's current GPS coordinates. Callers are expected to
//   /// have already confirmed [isServiceEnabled]/[requestPermission]; errors
//   /// (denied/disabled/timeout) propagate to the caller's try/catch.
//   Future<({double latitude, double longitude})> getCurrentPosition();
//
//   /// Continuous position updates for live tracking, emitting only once the
//   /// device has moved at least [distanceFilterMeters] since the last fix.
//   ///
//   /// Keeps producing fixes while the app is backgrounded or the screen is
//   /// off — see [LocationServiceImpl] for how each platform sustains that.
//   Stream<({double latitude, double longitude})> positionStream({
//     required int distanceFilterMeters,
//   });
// }
//
// class LocationServiceImpl implements LocationService {
//   @override
//   Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();
//
//   @override
//   Future<bool> hasPermission() async {
//     final serviceEnabled = await isServiceEnabled();
//     if (!serviceEnabled) return false;
//     final permission = await Geolocator.checkPermission();
//     return permission == LocationPermission.always ||
//         permission == LocationPermission.whileInUse;
//   }
//
//   @override
//   Future<bool> openAppSettings() => Geolocator.openAppSettings();
//
//   @override
//   Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
//
//   /// Only ever asks for "while in use".
//   ///
//   /// That is deliberately enough: tracking is always started by the provider
//   /// acting inside the app (going on duty, or opening a live order), and the
//   /// Android foreground service configured in [positionStream] is what keeps
//   /// the fixes coming after they leave the app. Asking for the "always"
//   /// grant instead would buy nothing here and would put the app through
//   /// Play Console's background-location review.
//   @override
//   Future<bool> requestPermission() async {
//     var permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//     }
//     return permission == LocationPermission.always ||
//         permission == LocationPermission.whileInUse;
//   }
//
//   @override
//   Future<({double latitude, double longitude})> getCurrentPosition() async {
//     final position = await Geolocator.getCurrentPosition(
//       locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
//     );
//     return (latitude: position.latitude, longitude: position.longitude);
//   }
//
//   @override
//   Stream<({double latitude, double longitude})> positionStream({
//     required int distanceFilterMeters,
//   }) {
//     return Geolocator.getPositionStream(
//       locationSettings: _settingsFor(distanceFilterMeters),
//     ).map(
//       (position) =>
//           (latitude: position.latitude, longitude: position.longitude),
//     );
//   }
//
//   /// Per-platform settings, because "keep tracking in the background" is a
//   /// different mechanism on each and neither is the default.
//   static LocationSettings _settingsFor(int distanceFilterMeters) {
//     if (Platform.isAndroid) return _androidSettings(distanceFilterMeters);
//     if (Platform.isIOS || Platform.isMacOS) {
//       return _appleSettings(distanceFilterMeters);
//     }
//     return LocationSettings(
//       accuracy: LocationAccuracy.high,
//       distanceFilter: distanceFilterMeters,
//     );
//   }
//
//   /// Android: passing a [ForegroundNotificationConfig] promotes geolocator's
//   /// location service to a foreground service (it already declares
//   /// `foregroundServiceType="location"` in its own manifest). Without it the
//   /// OS throttles — then stops — updates seconds after the app loses focus,
//   /// which is exactly the "the map freezes when the driver locks the screen"
//   /// failure.
//   ///
//   /// [setOngoing] keeps the provider from swiping the notification away
//   /// while on duty, and [enableWakeLock] stops the fixes from being batched
//   /// up and delivered all at once when the device next wakes.
//   static AndroidSettings _androidSettings(int distanceFilterMeters) {
//     return AndroidSettings(
//       accuracy: LocationAccuracy.high,
//       distanceFilter: distanceFilterMeters,
//       foregroundNotificationConfig: ForegroundNotificationConfig(
//         notificationTitle: 'tracking.notificationTitle'.tr(),
//         notificationText: 'tracking.notificationBody'.tr(),
//         notificationChannelName: 'tracking.notificationChannelName'.tr(),
//         // Its own pin icon rather than the push bell: this notification says
//         // "we are reading your location", not "you have a message".
//         notificationIcon: const AndroidResource(
//           name: 'ic_tracking',
//           defType: 'drawable',
//         ),
//         enableWakeLock: true,
//         setOngoing: true,
//       ),
//     );
//   }
//
//   /// iOS: [AppleSettings.allowBackgroundLocationUpdates] is what lets
//   /// CoreLocation deliver fixes with the app suspended, and it **requires**
//   /// `UIBackgroundModes: location` in `Info.plist` — CoreLocation throws at
//   /// runtime otherwise, so the two must never be changed apart.
//   ///
//   /// [showBackgroundLocationIndicator] surfaces the blue status bar while
//   /// this is running, and [pauseLocationUpdatesAutomatically] stays off so
//   /// iOS doesn't decide on its own that a provider sitting at a traffic
//   /// light has stopped moving for good.
//   static AppleSettings _appleSettings(int distanceFilterMeters) {
//     return AppleSettings(
//       accuracy: LocationAccuracy.high,
//       distanceFilter: distanceFilterMeters,
//       activityType: ActivityType.automotiveNavigation,
//       allowBackgroundLocationUpdates: true,
//       showBackgroundLocationIndicator: true,
//       pauseLocationUpdatesAutomatically: false,
//     );
//   }
// }
