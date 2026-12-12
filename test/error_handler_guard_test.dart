import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/network/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ErrorHandler.guard', () {
    test('wraps a returned value in success', () async {
      final result = await ErrorHandler.guard(() async => 42);
      expect(result.fold(onSuccess: (data) => data, onFailure: (_) => -1), 42);
    });

    test('maps a thrown error to a failure', () async {
      final result = await ErrorHandler.guard<int>(
        () async => throw StateError('boom'),
      );
      expect(
        result.fold(onSuccess: (_) => null, onFailure: (f) => f),
        isA<UnknownFailure>(),
      );
    });

    test('maps an ApiException through handleException', () async {
      final result = await ErrorHandler.guard<void>(
        () async => throw const ApiException(code: 401),
      );
      expect(
        result.fold(onSuccess: (_) => null, onFailure: (f) => f),
        isA<AuthFailure>(),
      );
    });
  });
}
