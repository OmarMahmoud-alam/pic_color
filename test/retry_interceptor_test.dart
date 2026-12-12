import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:pic_color/core/network/retry_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this._statuses);

  final List<int> _statuses;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final status = _statuses[calls.clamp(0, _statuses.length - 1)];
    calls++;
    return ResponseBody.fromString('{}', status);
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_ScriptedAdapter adapter) {
  final dio = Dio()
    ..httpClientAdapter = adapter
    ..options.validateStatus = (_) => true;
  dio.interceptors.add(RetryInterceptor(dio, baseDelay: Duration.zero));
  return dio;
}

void main() {
  test('retries a GET on 5xx until it succeeds', () async {
    final adapter = _ScriptedAdapter([503, 502, 200]);
    final response = await _dio(adapter).get<dynamic>('https://x.test');
    expect(response.statusCode, 200);
    expect(adapter.calls, 3);
  });

  test('gives up after maxRetries and returns the last response', () async {
    final adapter = _ScriptedAdapter([500]);
    final response = await _dio(adapter).get<dynamic>('https://x.test');
    expect(response.statusCode, 500);
    expect(adapter.calls, 3);
  });

  test('never retries a POST', () async {
    final adapter = _ScriptedAdapter([500, 200]);
    final response = await _dio(adapter).post<dynamic>('https://x.test');
    expect(response.statusCode, 500);
    expect(adapter.calls, 1);
  });
}
