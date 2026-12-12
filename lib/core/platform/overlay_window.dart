import 'dart:async';

import 'package:flutter/services.dart';

import 'platform_channels.dart';

enum HapticKind { light, medium }

/// Bubble position as fractions (0–1) of the screen.
class BubblePosition {
  const BubblePosition(this.x, this.y);

  final double x;
  final double y;
}

/// Overlay engine only: the native window that hosts it.
///
/// Drag and edge snap happen natively (specs/001 research R8); Dart hears
/// about them through the event streams.
abstract class OverlayWindow {
  /// A short touch on the collapsed bubble.
  Stream<void> get bubbleTaps;

  /// Where the bubble settled after a drag.
  Stream<BubblePosition> get bubbleMoves;

  /// The screen rotated; a frozen frame no longer matches it.
  Stream<void> get configurationChanges;

  /// The bubble was dropped on the ✕ target. Clean up, then stop the
  /// service through `OverlayBridge.stop`.
  Stream<void> get stopRequests;

  Future<void> expand();
  Future<void> collapse();
  Future<void> moveBubble(BubblePosition position);
  Future<void> setBubbleSize(int dp);
  Future<void> copyToClipboard(String text);
  Future<void> haptic(HapticKind kind);
  Future<void> openApp({String? route});

  /// F32: listen to the accelerometer; a shake arrives as a bubble tap.
  Future<void> setShakeEnabled({required bool enabled});

  /// F24: warms the speech engine up (or frees it).
  Future<void> setSpeechEnabled({required bool enabled});

  /// F24: says [text] in [languageCode], cutting off the previous one.
  Future<void> speak(String text, String languageCode);
}

class MethodChannelOverlayWindow implements OverlayWindow {
  MethodChannelOverlayWindow({
    MethodChannel channel = const MethodChannel(PlatformChannels.window),
  }) : _channel = channel {
    _channel.setMethodCallHandler(_onNativeCall);
  }

  final MethodChannel _channel;
  final _taps = StreamController<void>.broadcast();
  final _moves = StreamController<BubblePosition>.broadcast();
  final _configuration = StreamController<void>.broadcast();
  final _stops = StreamController<void>.broadcast();

  @override
  Stream<void> get bubbleTaps => _taps.stream;
  @override
  Stream<BubblePosition> get bubbleMoves => _moves.stream;
  @override
  Stream<void> get configurationChanges => _configuration.stream;
  @override
  Stream<void> get stopRequests => _stops.stream;

  Future<void> _onNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'bubbleTapped':
        _taps.add(null);
      case 'bubbleMoved':
        final arguments = call.arguments as Map<Object?, Object?>;
        _moves.add(
          BubblePosition(
            (arguments['x']! as num).toDouble(),
            (arguments['y']! as num).toDouble(),
          ),
        );
      case 'configurationChanged':
        _configuration.add(null);
      case 'stopRequested':
        _stops.add(null);
    }
  }

  @override
  Future<void> expand() => _channel.invokeMethod<void>('expand');

  @override
  Future<void> collapse() => _channel.invokeMethod<void>('collapse');

  @override
  Future<void> moveBubble(BubblePosition position) => _channel
      .invokeMethod<void>('moveBubble', {'x': position.x, 'y': position.y});

  @override
  Future<void> setBubbleSize(int dp) =>
      _channel.invokeMethod<void>('setBubbleSize', {'dp': dp});

  @override
  Future<void> copyToClipboard(String text) =>
      _channel.invokeMethod<void>('copyToClipboard', {'text': text});

  @override
  Future<void> haptic(HapticKind kind) =>
      _channel.invokeMethod<void>('haptic', {'kind': kind.name});

  @override
  Future<void> setShakeEnabled({required bool enabled}) =>
      _channel.invokeMethod<void>('setShakeEnabled', {'enabled': enabled});

  @override
  Future<void> setSpeechEnabled({required bool enabled}) =>
      _channel.invokeMethod<void>('setSpeechEnabled', {'enabled': enabled});

  @override
  Future<void> speak(String text, String languageCode) => _channel
      .invokeMethod<void>('speak', {'text': text, 'language': languageCode});

  @override
  Future<void> openApp({String? route}) =>
      _channel.invokeMethod<void>('openApp', {'route': route});
}
