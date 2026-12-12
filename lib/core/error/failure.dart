import 'package:pic_color/translate/translate.dart';
import 'package:flutter/widgets.dart';

import 'package:pic_color/core/platform/platform_channels.dart';

/// Base type for every domain-level failure. [message] is a translation key
/// (resolved via `.tr(context)`) rather than raw text, so failures stay
/// localizable without the data/domain layers depending on `BuildContext`.
abstract class Failure {
  final String message;

  const Failure(this.message);

  /// Localized, user-friendly message for this failure.
  String userMessage(BuildContext context) => message.tr(context);
}

/// 403 forbidden.
class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'errors.forbidden']);
}

/// A native channel call failed — permission missing, service not running,
/// capture failed (`docs/DATA.md` §4).
class PlatformFailure extends Failure {
  const PlatformFailure([super.message = 'errors.platform']);

  factory PlatformFailure.fromCode(String code) =>
      PlatformFailure(switch (code) {
        PlatformErrorCodes.permissionDenied => 'errors.permissionDenied',
        PlatformErrorCodes.notRunning => 'errors.notRunning',
        PlatformErrorCodes.captureFailed => 'errors.captureFailed',
        PlatformErrorCodes.serviceDisabled => 'errors.serviceDisabled',
        _ => 'errors.platform',
      });
}

/// Anything else (unexpected/unmapped errors).
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'errors.unknown']);
}
