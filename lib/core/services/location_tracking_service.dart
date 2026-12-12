// DISABLED: location support is switched off in flutter_core.
// To re-enable: uncomment this file, restore geolocator/geocoding/
// flutter_map/latlong2 in pubspec.yaml, and uncomment the registrations
// in core/locator/service_locator.dart.

// import 'dart:async';
//
// import 'package:pic_color/core/config/app_config_service.dart';
// import 'package:pic_color/core/network/api_constants.dart';
// import 'package:pic_color/core/network/api_consumer.dart';
// import 'package:pic_color/core/services/location_service.dart';
//
// /// Live GPS tracking: streams the provider's position while they're on duty
// /// and publishes it to `PUT provider/api/v1/me/location`, which the backend
// /// mirrors into Firebase RTDB for the client app's live map.
// ///
// /// Cadence comes from `GET general/api/v1/provider/init`
// /// ([AppConfig.locationUpdateDistanceMeters] gates *when* the device emits a
// /// fix, [AppConfig.locationUpdateIntervalSeconds] rate-limits *how often* one
// /// is uploaded), so the server can retune tracking without an app release.
// ///
// /// Lives in core rather than in a feature: tracking outlives the Home screen
// /// and is stopped from Settings on logout.
// ///
// /// **Holders, not start/stop.** Two independent things want tracking on — the
// /// duty toggle and every live order — and the one that finishes first must not
// /// switch off the GPS the other is still relying on. So callers [acquire] a
// /// named hold and [release] it; the stream runs while at least one hold is
// /// open. This is what keeps a provider who is *on the way* publishing their
// /// position after they leave the order screen: the order's hold outlives the
// /// screen, and the platform's background configuration (see [LocationService])
// /// carries it through the app being backgrounded or the screen locked.
// abstract class LocationTrackingService {
//   bool get isTracking;
//
//   /// Every GPS fix this service receives, broadcast so screens can follow the
//   /// provider live without opening a second (battery-expensive) subscription.
//   ///
//   /// Emits on *every* fix, unlike the upload, which stays rate-limited to
//   /// [AppConfig.locationUpdateIntervalSeconds] — a marker should keep pace
//   /// with the device even when the server doesn't need to hear about it yet.
//   Stream<({double latitude, double longitude})> get positions;
//
//   /// The most recent fix, for screens that open mid-stream and would
//   /// otherwise render nothing until the provider next moves.
//   ({double latitude, double longitude})? get lastPosition;
//
//   /// Opens a hold under [holder] and starts tracking if this is the first
//   /// one. Idempotent per holder, and silent when location is off or
//   /// permission is refused — going on duty must not fail because tracking
//   /// couldn't start.
//   Future<void> acquire(String holder);
//
//   /// Drops [holder]'s hold, stopping the GPS stream only once no holder is
//   /// left. Releasing a holder that never acquired is a no-op.
//   Future<void> release(String holder);
//
//   /// Drops every hold at once — for logout and session expiry, where no
//   /// caller is left to release its own.
//   Future<void> releaseAll();
// }
//
// /// The names holds are opened under.
// ///
// /// A holder name is an identity, not a counter: the same order acquiring
// /// twice (the details screen and the full-screen map, say) holds tracking
// /// once and releases it once.
// class TrackingHolder {
//   const TrackingHolder._();
//
//   /// The provider's availability toggle — on duty, they're on the client's
//   /// live map whether or not they have an order.
//   static const String duty = 'duty';
//
//   /// A live order the provider is executing.
//   static String order(String orderId) => 'order:$orderId';
// }
//
// class LocationTrackingServiceImpl implements LocationTrackingService {
//   LocationTrackingServiceImpl({
//     required LocationService locationService,
//     required AppConfigService appConfigService,
//     required ApiConsumer apiConsumer,
//   }) : _locationService = locationService,
//        _appConfigService = appConfigService,
//        _apiConsumer = apiConsumer;
//
//   final LocationService _locationService;
//   final AppConfigService _appConfigService;
//   final ApiConsumer _apiConsumer;
//
//   StreamSubscription<({double latitude, double longitude})>? _subscription;
//   Timer? _drainTimer;
//
//   /// The in-flight [start], so overlapping callers join it instead of each
//   /// opening their own stream. [isTracking] cannot cover this on its own:
//   /// it only flips once the subscription exists, several awaits (service
//   /// check, permission prompt, first fix) after [start] was entered.
//   Future<void>? _starting;
//
//   final _positions =
//       StreamController<({double latitude, double longitude})>.broadcast();
//
//   /// Latest fix not yet accepted by the server.
//   ({double latitude, double longitude})? _pending;
//   ({double latitude, double longitude})? _lastPosition;
//   DateTime? _lastPushAt;
//
//   /// Who currently needs tracking on — see [TrackingHolder].
//   final Set<String> _holders = <String>{};
//
//   @override
//   bool get isTracking => _subscription != null;
//
//   @override
//   Stream<({double latitude, double longitude})> get positions =>
//       _positions.stream;
//
//   @override
//   ({double latitude, double longitude})? get lastPosition => _lastPosition;
//
//   @override
//   Future<void> acquire(String holder) {
//     _holders.add(holder);
//     return _start();
//   }
//
//   @override
//   Future<void> release(String holder) {
//     if (!_holders.remove(holder)) return Future.value();
//     if (_holders.isNotEmpty) return Future.value();
//     return _stop();
//   }
//
//   @override
//   Future<void> releaseAll() {
//     _holders.clear();
//     return _stop();
//   }
//
//   /// Joins an in-flight start rather than racing it. Two callers arriving
//   /// together is the normal case, not an edge one — `getProvider()` syncs
//   /// tracking to the server's work status at the same moment the Home screen
//   /// acts on the provider's own toggle. Before this guard both would win the
//   /// `isTracking` check and open a stream, and the second would overwrite
//   /// `_subscription` — orphaning the first, and with it the Android
//   /// foreground service holding a wake lock that nothing could ever stop.
//   Future<void> _start() {
//     if (isTracking) return Future.value();
//     return _starting ??= _openStream().whenComplete(() => _starting = null);
//   }
//
//   Future<void> _openStream() async {
//     if (!await _locationService.isServiceEnabled()) return;
//     if (!await _locationService.requestPermission()) return;
//
//     final config = _appConfigService.config;
//
//     _subscription = _locationService
//         .positionStream(
//           distanceFilterMeters: config.locationUpdateDistanceMeters,
//         )
//         .listen(
//           (position) {
//             _pending = position;
//             _publish(position);
//             _pushIfDue();
//           },
//           // A dropped GPS fix must not tear down tracking for the session.
//           onError: (Object _) {},
//         );
//
//     // Periodic drain switched off on request: location is now pushed only
//     // when the device reports a new fix, never on a repeating timer. Nothing
//     // else changed — re-enabling tracking's retry/drain is uncommenting this.
//     // _drainTimer = Timer.periodic(
//     //   Duration(seconds: config.locationUpdateIntervalSeconds),
//     //   (_) => _pushIfDue(),
//     // );
//
//     // Publish where the provider is now instead of waiting for them to move.
//     try {
//       final position = await _locationService.getCurrentPosition();
//       _pending = position;
//       _publish(position);
//       await _pushIfDue();
//     } catch (_) {}
//   }
//
//   /// Settles any in-flight start first. Going off duty while the permission
//   /// prompt is still open would otherwise tear down nothing, and the start
//   /// would then hand back a live subscription nobody asked for any more.
//   Future<void> _stop() async {
//     if (_starting != null) {
//       await _starting;
//     }
//     // A hold taken while we were waiting out that start still needs the
//     // stream. Without this re-read the new holder would silently lose its
//     // tracking to a stop that was decided before it ever asked.
//     if (_holders.isNotEmpty) return;
//
//     await _subscription?.cancel();
//     _subscription = null;
//     _drainTimer?.cancel();
//     _drainTimer = null;
//     _pending = null;
//     _lastPushAt = null;
//     // [lastPosition] deliberately survives a stop: it is the last place the
//     // provider is known to have been, which is still the right thing to draw
//     // on a map after they go off duty.
//   }
//
//   void _publish(({double latitude, double longitude}) position) {
//     _lastPosition = position;
//     if (!_positions.isClosed) _positions.add(position);
//   }
//
//   Future<void> _pushIfDue() async {
//     final pending = _pending;
//     if (pending == null) return;
//
//     final lastPushAt = _lastPushAt;
//     final interval = Duration(
//       seconds: _appConfigService.config.locationUpdateIntervalSeconds,
//     );
//     if (lastPushAt != null &&
//         DateTime.now().difference(lastPushAt) < interval) {
//       return;
//     }
//
//     _pending = null;
//     _lastPushAt = DateTime.now();
//     try {
//       await _apiConsumer.put(
//         ApiConstants.meLocation,
//         body: {'latitude': pending.latitude, 'longitude': pending.longitude},
//       );
//     } catch (_) {
//       // Put the fix back so the next drain retries it — unless a newer one
//       // has already landed, which supersedes it.
//       _pending ??= pending;
//     }
//   }
// }
