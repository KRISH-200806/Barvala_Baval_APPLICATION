import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';

class Logger {
  static void log(String message) {
    if (kDebugMode && ApiEndPoint.enableLogging) {
      final time = DateTime.now().toIso8601String();
      dev.log('[$time] $message', name: 'AppLogger');
    }
  }

  static void logError(
    String message, {
    dynamic error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode && ApiEndPoint.enableLogging) {
      final time = DateTime.now().toIso8601String();
      dev.log(
        '[$time] ERROR: $message',
        name: 'AppLogger',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

extension LoggerExtension<T> on T? {
  T? get log {
    dev.log(toString());
    return this;
  }

  T? logWithName(String name) {
    dev.log(toString(), name: name);
    return this;
  }
}
