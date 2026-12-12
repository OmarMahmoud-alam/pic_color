import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/platform/platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const captureChannel = MethodChannel(PlatformChannels.capture);
  const overlayChannel = MethodChannel(PlatformChannels.overlay);
  const windowChannel = MethodChannel(PlatformChannels.window);

  tearDown(() {
    messenger.setMockMethodCallHandler(captureChannel, null);
    messenger.setMockMethodCallHandler(overlayChannel, null);
    messenger.setMockMethodCallHandler(windowChannel, null);
  });

  test('capture parses the reply documented in DATA.md §4', () async {
    final rgba = Uint8List.fromList([29, 161, 242, 255, 0, 0, 0, 255]);
    messenger.setMockMethodCallHandler(captureChannel, (call) async {
      expect(call.method, 'capture');
      return {
        'width': 2,
        'height': 1,
        'densityDpi': 420,
        'rgba': rgba,
        'sourcePackage': 'com.twitter.android',
        'sourceLabel': 'X',
      };
    });
    final screen = await const MethodChannelScreenCaptureService().capture();
    expect(screen.frame.pixelAt(0, 0), const ArgbColor(0xFF1DA1F2));
    expect(screen.frame.densityDpi, 420);
    expect(screen.sourcePackage, 'com.twitter.android');
    expect(screen.sourceLabel, 'X');
  });

  test('native error codes become PlatformFailure keys', () async {
    messenger.setMockMethodCallHandler(captureChannel, (call) async {
      throw PlatformException(code: PlatformErrorCodes.permissionDenied);
    });
    final result = await ErrorHandler.guard(
      const MethodChannelScreenCaptureService().capture,
    );
    result.fold(
      onSuccess: (_) => fail('expected a failure'),
      onFailure: (failure) {
        expect(failure, isA<PlatformFailure>());
        expect(failure.message, 'errors.permissionDenied');
      },
    );
  });

  test('overlay bridge relays native events and parses status', () async {
    messenger.setMockMethodCallHandler(overlayChannel, (call) async {
      return call.method == 'status' ? 'running' : null;
    });
    final bridge = MethodChannelOverlayBridge();
    expect(await bridge.status(), OverlayStatus.running);

    final statuses = <OverlayStatus>[];
    var libraryEvents = 0;
    bridge.statusChanges.listen(statuses.add);
    bridge.libraryChanges.listen((_) => libraryEvents++);

    Future<void> nativeSends(String method, [Object? arguments]) =>
        messenger.handlePlatformMessage(
          PlatformChannels.overlay,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, arguments),
          ),
          (_) {},
        );
    await nativeSends('statusChanged', {'status': 'starting'});
    await nativeSends('libraryChanged');
    await Future<void>.delayed(Duration.zero);

    expect(statuses, [OverlayStatus.starting]);
    expect(libraryEvents, 1);
  });

  test('the overlay engine tells native that the library changed', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(overlayChannel, (call) async {
      calls.add(call.method);
      return null;
    });
    final bridge = MethodChannelOverlayBridge();
    await bridge.notifyLibraryChanged();
    await bridge.shareText('#1DA1F2');
    expect(calls, ['notifyLibraryChanged', 'shareText']);
  });

  test('unknown status names fall back to stopped', () {
    expect(OverlayStatus.fromName('bogus'), OverlayStatus.stopped);
    expect(OverlayStatus.fromName(null), OverlayStatus.stopped);
  });

  test('window relays bubble events and sends its commands', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(windowChannel, (call) async {
      calls.add(call);
      return null;
    });
    final window = MethodChannelOverlayWindow();
    var taps = 0;
    var rotations = 0;
    var stops = 0;
    final moves = <BubblePosition>[];
    window.bubbleTaps.listen((_) => taps++);
    window.bubbleMoves.listen(moves.add);
    window.configurationChanges.listen((_) => rotations++);
    window.stopRequests.listen((_) => stops++);

    Future<void> nativeSends(String method, [Object? arguments]) =>
        messenger.handlePlatformMessage(
          PlatformChannels.window,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, arguments),
          ),
          (_) {},
        );
    await nativeSends('bubbleTapped');
    await nativeSends('bubbleMoved', {'x': 1.0, 'y': 0.25});
    await nativeSends('configurationChanged');
    await nativeSends('stopRequested');
    await Future<void>.delayed(Duration.zero);

    expect(taps, 1);
    expect(rotations, 1);
    expect(stops, 1);
    expect(moves.single.x, 1.0);
    expect(moves.single.y, 0.25);

    await window.expand();
    await window.moveBubble(const BubblePosition(0, 0.5));
    expect(calls.map((call) => call.method), ['expand', 'moveBubble']);
    expect(calls.last.arguments, {'x': 0.0, 'y': 0.5});
  });

  test('reportFrozenShown reaches the capture channel', () async {
    final methods = <String>[];
    messenger.setMockMethodCallHandler(captureChannel, (call) async {
      methods.add(call.method);
      return null;
    });
    await const MethodChannelScreenCaptureService().reportFrozenShown();
    expect(methods, ['reportFrozenShown']);
  });
}
