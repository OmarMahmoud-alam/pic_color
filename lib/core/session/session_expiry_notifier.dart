import 'package:flutter/foundation.dart';

/// Signals that the cached session died mid-use — the server answered 401,
/// so the token was dropped and the user has to sign in again.
///
/// The network layer raises this; the app root listens and navigates. Keeping
/// it a plain notifier is what lets `DioConsumer` stay unaware of the router
/// and of any feature's route names.
class SessionExpiryNotifier extends ChangeNotifier {
  void notifyExpired() => notifyListeners();
}
