import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/platform/overlay_status.dart';
import 'package:pic_color/features/home/presentation/cubit/home_cubit.dart';
import 'package:pic_color/features/overlay_bubble/presentation/cubit/overlay_bubble_cubit.dart';
import 'package:pic_color/features/permissions/data/models/permission_step.dart';
import 'package:pic_color/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:pic_color/translate/locale_keys.dart';

void main() {
  group('OverlayBubbleState.notice', () {
    test('none while idle or loading', () {
      expect(const OverlayBubbleState().notice, isNull);
      expect(
        const OverlayBubbleState(captureStatus: RequestStatus.loading).notice,
        isNull,
      );
    });

    test('declined consent and other failures', () {
      expect(
        const OverlayBubbleState(
          captureStatus: RequestStatus.failure,
          errorMessage: LocaleKeys.errorsPermissionDenied,
        ).notice,
        CaptureNotice.consent,
      );
      expect(
        const OverlayBubbleState(
          captureStatus: RequestStatus.failure,
          errorMessage: LocaleKeys.errorsUnknown,
        ).notice,
        CaptureNotice.failed,
      );
    });
  });

  group('HomeState', () {
    test('title, chip and warning follow the bubble', () {
      const running = HomeState(bubble: OverlayStatus.running);
      expect(running.titleKey, LocaleKeys.homeBubbleRunning);
      expect(running.chipKey, LocaleKeys.homeBubbleReady);
      expect(running.warningKey, isNull);

      const failed = HomeState(toggleStatus: RequestStatus.failure);
      expect(failed.titleKey, LocaleKeys.homeBubbleStopped);
      expect(failed.chipKey, isNull);
      expect(failed.warningKey, LocaleKeys.errorsUnknown);
    });
  });

  group('PermissionsState.startHintKey', () {
    const granted = PermissionStep(
      kind: PermissionKind.overlay,
      isGranted: true,
      isRequired: true,
    );
    const missing = PermissionStep(
      kind: PermissionKind.overlay,
      isGranted: false,
      isRequired: true,
    );

    test('explains why Start is off, then disappears', () {
      expect(
        const PermissionsState(steps: [missing]).startHintKey,
        LocaleKeys.permissionsStartHint,
      );
      expect(const PermissionsState(steps: [granted]).startHintKey, isNull);
    });

    test('a failed start shows its error', () {
      expect(
        const PermissionsState(
          steps: [granted],
          startStatus: RequestStatus.failure,
          errorMessage: LocaleKeys.homeMissingPermission,
        ).startHintKey,
        LocaleKeys.homeMissingPermission,
      );
    });
  });
}
