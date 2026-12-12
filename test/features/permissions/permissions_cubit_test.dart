import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/permissions/data/models/permission_step.dart';
import 'package:pic_color/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:pic_color/features/permissions/presentation/cubit/permissions_cubit.dart';

class _FakeRepository implements PermissionsRepository {
  bool overlay = false;
  bool notifications = false;
  bool usage = false;
  bool startResult = true;
  @override
  bool completedOnce = false;
  final allowed = <PermissionKind>[];
  int starts = 0;

  @override
  Future<ApiResult<List<PermissionStep>>> loadSteps() async =>
      ApiResult.success([
        PermissionStep(
          kind: PermissionKind.overlay,
          isRequired: true,
          isGranted: overlay,
        ),
        PermissionStep(
          kind: PermissionKind.notifications,
          isRequired: true,
          isGranted: notifications,
        ),
        PermissionStep(
          kind: PermissionKind.usageAccess,
          isRequired: false,
          isGranted: usage,
        ),
      ]);

  @override
  Future<ApiResult<void>> allow(PermissionKind kind) async {
    allowed.add(kind);
    if (kind == PermissionKind.notifications) notifications = true;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<bool>> startBubble() async {
    starts++;
    return ApiResult.success(startResult);
  }
}

bool _granted(PermissionsState state, PermissionKind kind) =>
    state.steps.firstWhere((step) => step.kind == kind).isGranted;

void main() {
  late _FakeRepository repository;
  late PermissionsCubit cubit;

  setUp(() {
    repository = _FakeRepository();
    cubit = PermissionsCubit(repository);
  });

  tearDown(() => cubit.close());

  test('initial load shows every step and Start disabled', () async {
    await cubit.load();
    expect(cubit.state.loadStatus, RequestStatus.success);
    expect(cubit.state.steps.map((step) => step.kind), [
      PermissionKind.overlay,
      PermissionKind.notifications,
      PermissionKind.usageAccess,
    ]);
    expect(cubit.state.visibleSteps, hasLength(3));
    expect(cubit.state.canStart, isFalse);
  });

  test('refresh on resume flips a step to granted', () async {
    await cubit.load();
    await cubit.allow(PermissionKind.overlay);
    expect(repository.allowed, [PermissionKind.overlay]);
    expect(_granted(cubit.state, PermissionKind.overlay), isFalse);

    repository.overlay = true; // granted in system settings
    await cubit.refresh();
    expect(_granted(cubit.state, PermissionKind.overlay), isTrue);
    expect(cubit.state.loadStatus, RequestStatus.success);
  });

  test('allowing notifications re-reads right away', () async {
    await cubit.load();
    await cubit.allow(PermissionKind.notifications);
    expect(_granted(cubit.state, PermissionKind.notifications), isTrue);
  });

  test('canStart only when overlay and notifications are granted', () async {
    repository.usage = true;
    repository.overlay = true;
    await cubit.load();
    expect(cubit.state.canStart, isFalse);

    await cubit.start();
    expect(repository.starts, 0);

    repository.notifications = true;
    repository.usage = false; // optional
    await cubit.refresh();
    expect(cubit.state.canStart, isTrue);

    await cubit.start();
    expect(repository.starts, 1);
    expect(cubit.state.startStatus, RequestStatus.success);
  });

  test('a refused start reports a failure', () async {
    repository
      ..overlay = true
      ..notifications = true
      ..startResult = false;
    await cubit.load();
    await cubit.start();
    expect(cubit.state.startStatus, RequestStatus.failure);
    expect(cubit.state.errorMessage, isNotNull);
  });

  test('a revoked step comes back, and alone on a return visit', () async {
    repository
      ..overlay = true
      ..notifications = true
      ..usage = true
      ..completedOnce = true;
    await cubit.load();
    expect(cubit.state.onlyMissing, isTrue);
    expect(cubit.state.visibleSteps, isEmpty);

    repository.overlay = false; // revoked in system settings
    await cubit.load(); // the app opens again
    expect(cubit.state.canStart, isFalse);
    expect(cubit.state.visibleSteps.map((step) => step.kind), [
      PermissionKind.overlay,
    ]);

    // Granted again: the card stays and flips instead of vanishing.
    repository.overlay = true;
    await cubit.refresh();
    expect(cubit.state.canStart, isTrue);
    expect(cubit.state.visibleSteps.single.isGranted, isTrue);
  });
}
