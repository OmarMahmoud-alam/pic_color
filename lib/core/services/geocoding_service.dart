// DISABLED: location support is switched off in flutter_core.
// To re-enable: uncomment this file, restore geolocator/geocoding/
// flutter_map/latlong2 in pubspec.yaml, and uncomment the registrations
// in core/locator/service_locator.dart.

// import 'package:geocoding/geocoding.dart';
//
// /// Turns coordinates into a human-readable address. The only place
// /// `geocoding` is touched — callers depend on this abstraction.
// ///
// /// Separate from `LocationService` (which owns `geolocator`) because this is
// /// a different capability with a different failure mode: reverse geocoding
// /// needs a network round-trip and a platform geocoder, so it can fail on a
// /// device whose GPS works fine.
// abstract class GeocodingService {
//   /// The address at [latitude]/[longitude] in [languageCode], or `null` when
//   /// the platform has no geocoder, returns no match, or errors. Callers show
//   /// a fallback rather than an error — an address is never load-bearing.
//   Future<String?> addressOf({
//     required double latitude,
//     required double longitude,
//     required String languageCode,
//   });
// }
//
// class GeocodingServiceImpl implements GeocodingService {
//   @override
//   Future<String?> addressOf({
//     required double latitude,
//     required double longitude,
//     required String languageCode,
//   }) async {
//     try {
//       await setLocaleIdentifier(languageCode);
//       final placemarks = await placemarkFromCoordinates(latitude, longitude);
//       if (placemarks.isEmpty) return null;
//       return _format(placemarks.first);
//     } catch (_) {
//       // No geocoder on the device, no network, or no match — all mean "no
//       // address to show", which the UI already handles by hiding the row.
//       return null;
//     }
//   }
//
//   /// Joins the parts the design shows (street, district, city) skipping any
//   /// the geocoder left blank, so the result never has dangling separators.
//   static String? _format(Placemark placemark) {
//     final parts = <String?>[
//       placemark.street,
//       placemark.subLocality,
//       placemark.locality,
//       placemark.administrativeArea,
//     ];
//
//     final seen = <String>{};
//     final kept = <String>[];
//     for (final part in parts) {
//       // Geocoders repeat values across fields (locality == adminArea is
//       // common), which would render as "الرياض - الرياض".
//       if (part == null || part.isEmpty || !seen.add(part)) continue;
//       kept.add(part);
//     }
//
//     return kept.isEmpty ? null : kept.join(' - ');
//   }
// }
