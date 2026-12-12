// DISABLED: location support is switched off in flutter_core.
// To re-enable: uncomment this file, restore geolocator/geocoding/
// flutter_map/latlong2 in pubspec.yaml, and uncomment the registrations
// in core/locator/service_locator.dart.

// import 'dart:math' as math;
//
// /// Great-circle geometry helpers for the order route.
// ///
// /// Used to keep the provider marker and the remaining-distance readout in
// /// sync with live GPS between server refreshes: `route.distance_km` is only
// /// as fresh as the last `PUT me/location` the backend accepted, whereas the
// /// device knows where it is right now.
// class GeoDistance {
//   const GeoDistance._();
//
//   static const double _earthRadiusKm = 6371.0088;
//
//   /// Great-circle distance in kilometres between two coordinates.
//   static double kilometresBetween({
//     required double fromLatitude,
//     required double fromLongitude,
//     required double toLatitude,
//     required double toLongitude,
//   }) {
//     final dLat = _toRadians(toLatitude - fromLatitude);
//     final dLon = _toRadians(toLongitude - fromLongitude);
//     final lat1 = _toRadians(fromLatitude);
//     final lat2 = _toRadians(toLatitude);
//
//     final a =
//         math.sin(dLat / 2) * math.sin(dLat / 2) +
//         math.sin(dLon / 2) *
//             math.sin(dLon / 2) *
//             math.cos(lat1) *
//             math.cos(lat2);
//
//     return 2 * _earthRadiusKm * math.asin(math.min(1, math.sqrt(a)));
//   }
//
//   /// Metres east (x) and north (y) of [originLatitude]/[originLongitude].
//   ///
//   /// An equirectangular approximation: exact enough over the few kilometres
//   /// an order route spans, and it keeps bearings and relative distances
//   /// truthful, which is all the route preview needs to place two markers.
//   static ({double east, double north}) offsetMetres({
//     required double originLatitude,
//     required double originLongitude,
//     required double latitude,
//     required double longitude,
//   }) {
//     const metresPerDegreeLatitude = 111320.0;
//     final metresPerDegreeLongitude =
//         metresPerDegreeLatitude * math.cos(_toRadians(originLatitude));
//
//     return (
//       east: (longitude - originLongitude) * metresPerDegreeLongitude,
//       north: (latitude - originLatitude) * metresPerDegreeLatitude,
//     );
//   }
//
//   static double _toRadians(double degrees) => degrees * math.pi / 180;
// }
