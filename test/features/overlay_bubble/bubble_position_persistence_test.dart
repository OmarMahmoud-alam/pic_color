import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/platform/platform.dart';
import 'package:pic_color/features/overlay_bubble/data/data_sources/bubble_position_local_data_source_impl.dart';
import 'package:pic_color/features/overlay_bubble/data/repositories/overlay_bubble_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWindow implements OverlayWindow {
  final moves = StreamController<BubblePosition>.broadcast();
  final moved = <BubblePosition>[];

  @override
  Stream<BubblePosition> get bubbleMoves => moves.stream;
  @override
  Future<void> moveBubble(BubblePosition position) async => moved.add(position);

  @override
  Stream<void> get bubbleTaps => const Stream.empty();
  @override
  Stream<void> get configurationChanges => const Stream.empty();
  @override
  Stream<void> get stopRequests => const Stream.empty();
  @override
  Future<void> expand() async {}
  @override
  Future<void> collapse() async {}
  @override
  Future<void> setBubbleSize(int dp) async {}
  @override
  Future<void> copyToClipboard(String text) async {}
  @override
  Future<void> haptic(HapticKind kind) async {}
  @override
  Future<void> openApp({String? route}) async {}
  @override
  Future<void> setShakeEnabled({required bool enabled}) async {}
  @override
  Future<void> setSpeechEnabled({required bool enabled}) async {}
  @override
  Future<void> speak(String text, String languageCode) async {}
}

class _UnusedCapture implements ScreenCaptureService {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _UnusedBridge implements OverlayBridge {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<(OverlayBubbleRepositoryImpl, _FakeWindow, LocalStorage)>
_build() async {
  final storage = await LocalStorage.ensureInitialized();
  final window = _FakeWindow();
  final repository = OverlayBubbleRepositoryImpl(
    _UnusedCapture(),
    window,
    _UnusedBridge(),
    BubblePositionLocalDataSourceImpl(storage),
  );
  return (repository, window, storage);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('bubbleMoved saves overlay.bubbleX / overlay.bubbleY', () async {
    final (repository, window, storage) = await _build();
    repository.startSavingPosition();
    window.moves.add(const BubblePosition(0, 0.62));
    await Future<void>.delayed(Duration.zero);

    expect(storage.readString('overlay.bubbleX'), '0.0');
    expect(storage.readString('overlay.bubbleY'), '0.62');
    await repository.dispose();
  });

  test('the saved position is restored with moveBubble on start', () async {
    SharedPreferences.setMockInitialValues({
      'overlay.bubbleX': '1.0',
      'overlay.bubbleY': '0.25',
    });
    final (repository, window, _) = await _build();
    await repository.restorePosition();

    expect(window.moved, hasLength(1));
    expect(window.moved.single.x, 1.0);
    expect(window.moved.single.y, 0.25);
  });

  test('nothing saved → the native default stays', () async {
    final (repository, window, _) = await _build();
    await repository.restorePosition();
    expect(window.moved, isEmpty);
  });

  test('a stop-start round trip keeps the position', () async {
    final (first, window, _) = await _build();
    first.startSavingPosition();
    window.moves.add(const BubblePosition(1, 0.8));
    await Future<void>.delayed(Duration.zero);
    await first.dispose();

    final (second, secondWindow, _) = await _build();
    await second.restorePosition();
    expect(secondWindow.moved.single.y, 0.8);
  });
}
