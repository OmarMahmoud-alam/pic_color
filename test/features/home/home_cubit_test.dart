import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_status.dart';
import 'package:pic_color/features/home/domain/repositories/home_repository.dart';
import 'package:pic_color/features/home/presentation/cubit/home_cubit.dart';

class _FakeRepository implements HomeRepository {
  final statuses = StreamController<OverlayStatus>.broadcast();
  bool granted = true;
  OverlayStatus current = OverlayStatus.stopped;
  int starts = 0;

  @override
  Stream<OverlayStatus> get statusChanges => statuses.stream;

  @override
  Future<ApiResult<OverlayStatus>> status() async => ApiResult.success(current);

  @override
  Future<ApiResult<bool>> hasRequiredPermissions() async =>
      ApiResult.success(granted);

  @override
  Future<ApiResult<bool>> start() async {
    starts++;
    return ApiResult.success(granted);
  }

  @override
  Future<ApiResult<void>> stop() async => const ApiResult.success(null);
}

void main() {
  late _FakeRepository repository;
  late HomeCubit cubit;

  setUp(() {
    repository = _FakeRepository();
    cubit = HomeCubit(repository);
  });

  tearDown(() => cubit.close());

  test('load reads the bubble status', () async {
    repository.current = OverlayStatus.running;
    await cubit.load();
    expect(cubit.state.bubble, OverlayStatus.running);
    expect(cubit.state.permissionsMissing, isFalse);
  });

  test('a revoked permission on resume flags permissionsMissing', () async {
    await cubit.load();
    repository.granted = false;
    await cubit.load();
    expect(cubit.state.permissionsMissing, isTrue);
  });

  test('a refused start flags permissionsMissing', () async {
    repository.granted = false;
    await cubit.toggle();
    expect(repository.starts, 1);
    expect(cubit.state.permissionsMissing, isTrue);
    expect(cubit.state.isOn, isFalse);
  });
}
