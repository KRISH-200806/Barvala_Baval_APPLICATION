import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:sabhaya_parivar/app/utils/helpers/extensions/extensions.dart';
import 'package:sabhaya_parivar/app/utils/helpers/injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';

class TokenInterceptor extends Interceptor {
  TokenInterceptor({required this.dio});

  final Dio dio;

  static const _multipartRetryHelpLink =
      'https://github.com/rodion-m/dio_smart_retry#retry-requests-with-multipartform-data';

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response != null) {
      ApiClient.handleAuthenticationFailure(err.response!);
    }
    handler.next(err);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Skip the token on the single retry after ResponseCode 9 (see onResponse).
    final skipToken = options.extra[_retriedWithoutTokenKey] == true;
    final token = getIt<SharedPreferences>().getToken;
    if (!skipToken && (token?.isNotEmpty ?? false)) {
      // Never log the token itself: logs can leave the device.
      options.headers['Authorization'] = 'Bearer $token';
      options.headers['content-type'] = 'application/json';
    } else if (skipToken) {
      options.headers.remove('Authorization');
    }

    handler.next(options);
  }

  static const _retriedWithoutTokenKey = '_retriedWithoutToken';

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final data = response.data;
    final isInvalidToken = data is Map && data['ResponseCode'] == 9;
    if (!isInvalidToken) {
      handler.next(response);
      return;
    }

    // Retry at most once. Before, a second ResponseCode 9 looped forever.
    if (response.requestOptions.extra[_retriedWithoutTokenKey] == true) {
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Invalid token (ResponseCode 9)',
        ),
      );
      return;
    }

    getIt<SharedPreferences>().setToken = null;
    var requestOptions = response.requestOptions;
    if (requestOptions.data is FormData) {
      try {
        requestOptions = _recreateOptions(response.requestOptions);
      } on RetryNotSupportedException catch (e) {
        handler.reject(DioException(requestOptions: requestOptions, error: e));
        return;
      }
    }
    requestOptions.extra[_retriedWithoutTokenKey] = true;

    // Always complete the handler. Before, an error in the retry left the
    // original request waiting forever.
    try {
      final retried = await dio.fetch<dynamic>(requestOptions);
      handler.resolve(retried);
    } on DioException catch (e) {
      handler.reject(e);
    } catch (e) {
      handler.reject(DioException(requestOptions: requestOptions, error: e));
    }
  }

  RequestOptions _recreateOptions(RequestOptions options) {
    if (options.data is! FormData) {
      throw ArgumentError(
        'requestOptions.data is not FormData',
        'requestOptions',
      );
    }
    final formData = options.data as FormData;
    final newFormData = FormData();
    newFormData.fields.addAll(formData.fields);
    for (final pair in formData.files) {
      final file = pair.value;
      if (file is MultipartFileRecreatable) {
        newFormData.files.add(MapEntry(pair.key, file.recreate()));
      } else {
        throw RetryNotSupportedException(
          'Use MultipartFileRecreatable class '
          'instead of MultipartFile to make retry available. '
          'See: $_multipartRetryHelpLink',
        );
      }
    }
    return options.copyWith(data: newFormData);
  }
}

class RetryNotSupportedException implements Exception {
  RetryNotSupportedException([this.message]);

  final String? message;

  @override
  String toString() {
    if (message == null) return 'RetryNotSupportedException';
    return 'RetryNotSupportedException: $message';
  }
}
