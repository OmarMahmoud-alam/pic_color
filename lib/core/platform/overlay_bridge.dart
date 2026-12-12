import 'dart:async';

import 'package:flutter/services.dart';

import 'overlay_status.dart';
import 'platform_channels.dart';

/// Starts/stops the floating bubble service and relays its events. Used by
/// both engines (the app and the overlay).
abstract class OverlayBridge {
  Future<bool> start();
  Future<void> stop();
  Future<OverlayStatus> status();
  Future<bool> canDrawOverlays();
  Future<void> openOverlaySettings();
  Future<bool> hasUsageAccess();
  Future<void> openUsageAccessSettings();
  Future<void> notifySettingsChanged();

  /// Overlay engine only: a color was saved, so the app reloads its library.
  Future<void> notifyLibraryChanged();

  /// Main app only: the system share sheet with [text].
  Future<void> shareText(String text);

  /// Main app only (F24): an installed voice for [languageCode] that works
  /// without the network.
  Future<bool> hasSpeechVoice(String languageCode);

  /// Main app only: the system text-to-speech settings, to get a voice.
  Future<void> openSpeechSettings();

  Stream<OverlayStatus> get statusChanges;
  Stream<void> get libraryChanges;
  Stream<void> get settingsChanges;
}

class MethodChannelOverlayBridge implements OverlayBridge {
  MethodChannelOverlayBridge({
    MethodChannel channel = const MethodChannel(PlatformChannels.overlay),
  }) : _channel = channel {
    _channel.setMethodCallHandler(_onNativeCall);
  }

  final MethodChannel _channel;
  final _status = StreamController<OverlayStatus>.broadcast();
  final _library = StreamController<void>.broadcast();
  final _settings = StreamController<void>.broadcast();

  @override
  Stream<OverlayStatus> get statusChanges => _status.stream;
  @override
  Stream<void> get libraryChanges => _library.stream;
  @override
  Stream<void> get settingsChanges => _settings.stream;

  Future<void> _onNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'statusChanged':
        final arguments = call.arguments as Map<Object?, Object?>?;
        _status.add(OverlayStatus.fromName(arguments?['status']));
      case 'libraryChanged':
        _library.add(null);
      case 'settingsChanged':
        _settings.add(null);
    }
  }

  @override
  Future<bool> start() async =>
      await _channel.invokeMethod<bool>('start') ?? false;

  @override
  Future<void> stop() => _channel.invokeMethod<void>('stop');

  @override
  Future<OverlayStatus> status() async =>
      OverlayStatus.fromName(await _channel.invokeMethod<String>('status'));

  @override
  Future<bool> canDrawOverlays() async =>
      await _channel.invokeMethod<bool>('canDrawOverlays') ?? false;

  @override
  Future<void> openOverlaySettings() =>
      _channel.invokeMethod<void>('openOverlaySettings');

  @override
  Future<bool> hasUsageAccess() async =>
      await _channel.invokeMethod<bool>('hasUsageAccess') ?? false;

  @override
  Future<void> openUsageAccessSettings() =>
      _channel.invokeMethod<void>('openUsageAccessSettings');

  @override
  Future<void> notifySettingsChanged() =>
      _channel.invokeMethod<void>('notifySettingsChanged');

  @override
  Future<void> notifyLibraryChanged() =>
      _channel.invokeMethod<void>('notifyLibraryChanged');

  @override
  Future<void> shareText(String text) =>
      _channel.invokeMethod<void>('shareText', {'text': text});

  @override
  Future<bool> hasSpeechVoice(String languageCode) async =>
      await _channel.invokeMethod<bool>('hasSpeechVoice', {
        'language': languageCode,
      }) ??
      false;

  @override
  Future<void> openSpeechSettings() =>
      _channel.invokeMethod<void>('openSpeechSettings');
}
