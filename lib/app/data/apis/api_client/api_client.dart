// ignore_for_file: unreachable_switch_default
import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/data/apis/interceptors/language_interceptor.dart';
import 'package:sabhaya_parivar/app/services/session_manager.dart';

// ignore: constant_identifier_names
enum RequestType { GET, POST, PUT, DELETE, MULTIPART_POST, MULTIPART_PUT }

class ApiClient {
  final Dio dio;

  /// All [ApiClient] instances share one [Dio], so connections (TCP + TLS)
  /// are reused and every request has a timeout. Before this, each call built
  /// a new Dio with no timeout, and a stalled request never completed.
  ApiClient() : dio = sharedDio;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  /// Longer send/receive window for multipart uploads (images).
  static const Duration uploadTimeout = Duration(seconds: 90);

  static Dio? _sharedDio;

  static Dio get sharedDio => _sharedDio ??= _createDio();

  /// Tests only: replace the shared client (for example with a fake adapter).
  @visibleForTesting
  static void debugSetSharedDio(Dio? dio) => _sharedDio = dio;

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: sendTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Token is read per request, so login/logout take effect immediately
    // even though the Dio instance is shared.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = getIt<SharedPreferences>().getToken;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else {
            options.headers.remove('Authorization');
          }
          handler.next(options);
        },
      ),
    );

    // Add language interceptor to automatically append language parameter
    dio.interceptors.add(LanguageInterceptor());

    // Interceptor to handle 401/403 auth errors centrally
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException error, ErrorInterceptorHandler handler) {
          if (error.response != null) {
            handleAuthenticationFailure(error.response!);
          }
          return handler.next(error);
        },
      ),
    );

    // Add pretty logger for debugging in debug mode only
    if (kDebugMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: true,
          error: true,
          compact: true,
          maxWidth: 100,
        ),
      );
    }
    return dio;
  }

  static Map<String, String> buildHeaders() {
    final header = <String, String>{'Content-Type': 'application/json'};

    String? deviceToken = getIt<SharedPreferences>().getToken;

    if (deviceToken != null && deviceToken.isNotEmpty) {
      header['Authorization'] = 'Bearer $deviceToken';
    }

    return header;
  }

  Future<Map<String, dynamic>> buildRequest(
    RequestType requestType,
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? multipartData,
    Map<String, dynamic>? multipartPutData,
    bool withoutMessage = false,
    CancelToken? cancelToken,
    Duration? timeout,
  }) async {
    Response response;
    final isUpload =
        requestType == RequestType.MULTIPART_POST ||
        requestType == RequestType.MULTIPART_PUT;
    final effectiveTimeout = timeout ?? (isUpload ? uploadTimeout : null);
    final options = effectiveTimeout == null
        ? null
        : Options(sendTimeout: effectiveTimeout, receiveTimeout: effectiveTimeout);

    try {
      switch (requestType) {
        case RequestType.GET:
          response = await dio.get(
            path,
            options: options,
            cancelToken: cancelToken,
          );
          break;
        case RequestType.POST:
          response = await dio.post(
            path,
            data: data,
            options: options,
            cancelToken: cancelToken,
          );
          break;
        case RequestType.PUT:
          response = await dio.put(
            path,
            data: data,
            options: options,
            cancelToken: cancelToken,
          );
          break;
        case RequestType.MULTIPART_POST:
          FormData formData = FormData();
          if (multipartData != null && multipartData.isNotEmpty) {
            for (var entry in multipartData.entries) {
              if (entry.value is List && (entry.value as List).isNotEmpty) {
                for (var item in entry.value) {
                  if (item is File) {
                    formData.files.add(
                      MapEntry(
                        entry.key,
                        await MultipartFile.fromFile(item.path),
                      ),
                    );
                  } else if (item is MultipartFile) {
                    formData.files.add(MapEntry(entry.key, item));
                  } else if (item != null && item.toString().isNotEmpty) {
                    formData.files.add(
                      MapEntry(
                        entry.key,
                        await MultipartFile.fromFile(item.toString()),
                      ),
                    );
                  }
                }
              } else if (entry.value is File) {
                formData.files.add(
                  MapEntry(
                    entry.key,
                    await MultipartFile.fromFile((entry.value as File).path),
                  ),
                );
              } else if (entry.value is MultipartFile) {
                formData.files.add(
                  MapEntry(entry.key, entry.value as MultipartFile),
                );
              } else if (entry.value != null) {
                formData.fields.add(
                  MapEntry(entry.key, entry.value.toString()),
                );
              }
            }
          }
          response = await dio.post(
            path,
            data: formData,
            options: options,
            cancelToken: cancelToken,
          );
          break;
        case RequestType.MULTIPART_PUT:
          FormData formData = FormData();
          if (multipartPutData != null && multipartPutData.isNotEmpty) {
            for (var entry in multipartPutData.entries) {
              if (entry.value is List && (entry.value as List).isNotEmpty) {
                for (var item in entry.value) {
                  if (item is File) {
                    formData.files.add(
                      MapEntry(
                        entry.key,
                        await MultipartFile.fromFile(item.path),
                      ),
                    );
                  } else if (item is MultipartFile) {
                    formData.files.add(MapEntry(entry.key, item));
                  } else if (item != null && item.toString().isNotEmpty) {
                    formData.files.add(
                      MapEntry(
                        entry.key,
                        await MultipartFile.fromFile(item.toString()),
                      ),
                    );
                  }
                }
              } else if (entry.value is File) {
                formData.files.add(
                  MapEntry(
                    entry.key,
                    await MultipartFile.fromFile((entry.value as File).path),
                  ),
                );
              } else if (entry.value is MultipartFile) {
                formData.files.add(
                  MapEntry(entry.key, entry.value as MultipartFile),
                );
              } else if (entry.value != null) {
                formData.fields.add(
                  MapEntry(entry.key, entry.value.toString()),
                );
              }
            }
          }
          response = await dio.put(
            path,
            data: formData,
            options: options,
            cancelToken: cancelToken,
          );
          break;
        case RequestType.DELETE:
          response = await dio.delete(
            path,
            options: options,
            cancelToken: cancelToken,
          );
          break;
        default:
          throw ArgumentError(AppStrings.T.lbl_invalid_request_type);
      }

      return withoutMessage
          ? responseWithoutMessage(response)
          : responseOfBodyRequest(response);
    } catch (error) {
      if (error is DioException) {
        log('==============Response body Error===============$error');
        return withoutMessage
            ? showErrorWithoutMessage(error)
            : showError(error);
      } else {
        rethrow;
      }
    }
  }

  Map<String, dynamic> responseOfBodyRequest(Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      log('Response ------ ${response.statusCode}');
      log('Response Message ------ ${response.data['message']}');
      return response.data;
    } else {
      throw errorOfBodyRequest(response);
    }
  }

  Map<String, dynamic> errorOfBodyRequest(Response response) {
    // Check for 401/403 authentication/member failure first
    handleAuthenticationFailure(response);

    if (response.statusCode == 400) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    } else if (response.statusCode == 401) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.unknown,
      );
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    }
  }

  Map<String, dynamic> responseWithoutMessage(Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      return response.data;
    } else {
      throw _handleNonSuccessStatusWithoutMessage(response);
    }
  }

  Map<String, dynamic> _handleNonSuccessStatusWithoutMessage(
    Response response,
  ) {
    // Check for 401/403 authentication/member failure first
    handleAuthenticationFailure(response);

    if (response.statusCode == 400) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    } else if (response.statusCode == 401) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.unknown,
      );
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    }
  }

  Map<String, dynamic> showErrorWithoutMessage(DioException error) {
    if (error.response != null) {
      return _handleNonSuccessStatusWithoutMessage(error.response!);
    } else {
      throw DioException(
        requestOptions: error.requestOptions,
        error: error.error,
        type: error.type,
      );
    }
  }

  Map<String, dynamic> showError(DioException error) {
    if (error.response != null) {
      // Check for 401/403 Forbidden with "Member/User does not exist" error
      handleAuthenticationFailure(error.response!);
      return errorOfBodyRequest(error.response!);
    } else {
      // Handle network/timeout errors when response is null
      String errorMessage = AppStrings.T.lbl_network_error;

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        errorMessage = AppStrings.T.lbl_connection_timeout_msg;
      } else if (error.type == DioExceptionType.connectionError) {
        errorMessage = AppStrings.T.lbl_no_internet_msg;
      } else if (error.type == DioExceptionType.cancel) {
        errorMessage = AppStrings.T.lbl_request_cancelled;
      }

      // Log the error for debugging
      log('Network Error: $errorMessage');

      throw DioException(
        requestOptions: error.requestOptions,
        error: error.error,
        type: error.type,
      );
    }
  }

  /// Check if the error response indicates an authentication/authorization failure
  /// or a deleted/non-existent user/member.
  static bool isAuthFailure(dynamic responseData, int? statusCode) {
    if (statusCode != 401 && statusCode != 403) {
      return false;
    }

    if (statusCode == 401) {
      return true;
    }

    if (responseData == null) {
      return statusCode == 403;
    }

    final strData = responseData.toString().toLowerCase();
    const authKeywords = [
      'member does not exist',
      'user does not exist',
      'member not exist',
      'user not exist',
      'member not found',
      'user not found',
      'authentication failed',
      'token_not_valid',
      'invalid token',
      'token is invalid',
      'given token not valid',
      'signature has expired',
      'user inactive or deleted',
      'not authenticated',
      'credentials were not provided',
      'unauthorized',
      'invalid user',
      'user deleted',
    ];

    for (final keyword in authKeywords) {
      if (strData.contains(keyword)) {
        return true;
      }
    }

    if (statusCode == 403) {
      if (responseData is Map &&
          (responseData.containsKey('error') ||
              responseData.containsKey('detail'))) {
        return true;
      }
    }

    return false;
  }

  /// Handle 401/403 auth and "Member does not exist" errors.
  /// Clears local session while preserving language and theme preferences,
  /// and redirects to the sign-in screen.
  static void handleAuthenticationFailure(Response response) {
    try {
      // Nobody is signed in (sign-in, sign-up, forgot password): a 401 there
      // is a wrong credential, not an expired session, so do not log out.
      if (!SessionManager.hasSession) return;
      if (isAuthFailure(response.data, response.statusCode)) {
        log('🔒 Authentication/Member failure detected (Status: ${response.statusCode}). Auto-logging out...');
        performLogoutAndNavigate();
      }
    } catch (e) {
      log('Error handling authentication failure: $e');
    }
  }

  static bool _isLoggingOut = false;

  /// Perform logout by clearing preferences (preserving appLocal & themeMode), Hive storage, and navigating to sign-in
  static Future<void> performLogoutAndNavigate() async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    try {
      // Dismiss any loading dialogs first
      EasyLoading.dismiss();

      // Close any open dialogs/bottomsheets
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      if (Get.isBottomSheetOpen ?? false) {
        Get.back();
      }

      // Clears prefs (keeps language and theme), Hive, HTTP cache and
      // per-user controller state, so the next sign-in starts clean.
      await SessionManager.clearLocalSession();

      log('✅ User session cleared due to authentication failure. Redirecting to sign in...');

      // Navigate to sign-in screen
      NavigationService.to.goToSignIn();

      // Show user-friendly notification
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: 'Member does not exist or session expired. Please sign in again.',
      );
    } catch (e) {
      log('Error during auto-logout: $e');
    } finally {
      Future.delayed(const Duration(seconds: 3), () {
        _isLoggingOut = false;
      });
    }
  }
}
