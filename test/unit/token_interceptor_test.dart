import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabhaya_parivar/app/utils/helpers/Interceptor/token_interceptor.dart';
import 'package:sabhaya_parivar/app/utils/helpers/injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Always answers with the "invalid token" body.
class _InvalidTokenAdapter implements HttpClientAdapter {
  int calls = 0;
  final List<String?> authHeaders = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    authHeaders.add(options.headers['Authorization'] as String?);
    return ResponseBody.fromString(
      jsonEncode({'ResponseCode': 9, 'message': 'invalid token'}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('ResponseCode 9 retries once without token, then fails (no loop)', () async {
    SharedPreferences.setMockInitialValues({'token': 'stale'});
    await getIt.reset();
    getIt.registerSingleton<SharedPreferences>(
      await SharedPreferences.getInstance(),
    );

    final adapter = _InvalidTokenAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local/'))
      ..httpClientAdapter = adapter;
    dio.interceptors.add(TokenInterceptor(dio: dio));

    await expectLater(
      dio.get<dynamic>('geography/district/').timeout(const Duration(seconds: 5)),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 2);
    expect(adapter.authHeaders.first, 'Bearer stale');
    expect(adapter.authHeaders.last, isNull);
  });
}
