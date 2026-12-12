import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/screen_frame.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/overlay_bubble/data/models/capture_outcome.dart';
import 'package:pic_color/features/overlay_bubble/domain/repositories/overlay_bubble_repository.dart';
import 'package:pic_color/features/overlay_bubble/presentation/cubit/overlay_bubble_cubit.dart';

CapturedScreen _screen() => CapturedScreen(
  frame: ScreenFrame(
    width: 1,
    height: 1,
    densityDpi: 160,
    rgba: Uint8List.fromList([10, 20, 30, 255]),
  ),
);

class _FakeRepository implements OverlayBubbleRepository {
  final taps = StreamController<void>.broadcast();
  final calls = <String>[];
  Completer<ApiResult<CaptureOutcome>> next = Completer();

  @override
  Stream<void> get bubbleTaps => taps.stream;

  @override
  Future<ApiResult<CaptureOutcome>> capture() {
    calls.add('capture');
    return next.future;
  }

  @override
  Future<ApiResult<void>> expand() async {
    calls.add('expand');
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> collapse() async {
    calls.add('collapse');
    return const ApiResult.success(null);
  }

  final stops = StreamController<void>.broadcast();

  @override
  Stream<void> get stopRequests => stops.stream;

  @override
  void startSavingPosition() => calls.add('save');

  @override
  Future<ApiResult<void>> restorePosition() async {
    calls.add('restore');
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> stop() async {
    calls.add('stop');
    return const ApiResult.success(null);
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  late _FakeRepository repository;
  late OverlayBubbleCubit cubit;

  setUp(() {
    repository = _FakeRepository();
    cubit = OverlayBubbleCubit(repository);
    expect(repository.calls, ['save']);
    repository.calls.clear();
  });

  tearDown(() => cubit.close());

  test('tap → loading → frozen, and the window expands', () async {
    repository.taps.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.captureStatus, RequestStatus.loading);
    expect(cubit.state.showsBubble, isFalse);

    repository.next.complete(
      ApiResult.success(
        CaptureOutcome(kind: CaptureKind.frozen, screen: _screen()),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.captureStatus, RequestStatus.success);
    expect(cubit.state.outcome!.isFrozen, isTrue);
    expect(cubit.state.showsNotice, isFalse);
    expect(repository.calls, ['capture', 'expand']);
  });

  test('blank frame → blocked notice', () async {
    repository.next.complete(
      ApiResult.success(
        CaptureOutcome(kind: CaptureKind.blocked, screen: _screen()),
      ),
    );
    await cubit.capture();
    expect(cubit.state.showsNotice, isTrue);
    expect(cubit.state.consentDeclined, isFalse);
  });

  test('PERMISSION_DENIED → consent notice with retry', () async {
    repository.next.complete(
      const ApiResult.failure(PlatformFailure('errors.permissionDenied')),
    );
    await cubit.capture();
    expect(cubit.state.captureStatus, RequestStatus.failure);
    expect(cubit.state.consentDeclined, isTrue);

    repository.next = Completer()
      ..complete(
        ApiResult.success(
          CaptureOutcome(kind: CaptureKind.frozen, screen: _screen()),
        ),
      );
    await cubit.captureAgain();
    expect(cubit.state.captureStatus, RequestStatus.success);
  });

  test('a second tap while busy is ignored', () async {
    unawaited(cubit.capture());
    await cubit.capture();
    expect(repository.calls, ['capture']);
    repository.next.complete(
      ApiResult.success(
        CaptureOutcome(kind: CaptureKind.frozen, screen: _screen()),
      ),
    );
  });

  test('dismiss collapses and shows the bubble again', () async {
    repository.next.complete(
      ApiResult.success(
        CaptureOutcome(kind: CaptureKind.frozen, screen: _screen()),
      ),
    );
    await cubit.capture();
    await cubit.dismiss();
    expect(cubit.state.showsBubble, isTrue);
    expect(repository.calls.last, 'collapse');
  });

  test('a drop on ✕ clears the notice, then stops the service', () async {
    repository.next.complete(
      ApiResult.success(
        CaptureOutcome(kind: CaptureKind.frozen, screen: _screen()),
      ),
    );
    await cubit.capture();
    repository.stops.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.showsBubble, isTrue);
    expect(repository.calls.last, 'stop');
  });
}
