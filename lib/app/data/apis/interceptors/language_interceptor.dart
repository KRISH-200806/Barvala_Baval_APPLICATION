import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'dart:developer';
import 'package:flutter/foundation.dart';

/// Interceptor that adds language query parameter to all API requests
class LanguageInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      // Get the current language from SharedPreferences
      final prefs = getIt<SharedPreferences>();
      String languageCode = prefs.getString('appLocal') ?? 'en';

      // Normalize the language code (in case it's stored as 'ગુજરાતી' or similar)
      if (languageCode.contains('ગુજરાતી') || languageCode == 'gu') {
        languageCode = 'gu';
      } else {
        languageCode = 'en';
      }

      // Add language to request headers (standard HTTP practice) instead of queryParameters
      // to avoid triggering unintended query filtering on backend APIs
      options.headers['Accept-Language'] = languageCode;

      if (kDebugMode) {
        log(
          '🌐 Language Interceptor: Adding Accept-Language=$languageCode to ${options.path}',
        );
      }
    } catch (e) {
      // If there's any error, default to English
      log('⚠️ Language Interceptor Error: $e, defaulting to English');
      options.headers['Accept-Language'] = 'en';
    }

    // Continue with the request
    super.onRequest(options, handler);
  }
}
