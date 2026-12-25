import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:sabhaya_parivar/app/utils/helpers/logger.dart';

/// Centralized service for managing Firebase Analytics.
/// Adheres to `.agents/rules/production-security-logging.md` and `.agents/rules/store-compliance.md`.
class AnalyticsService {
  AnalyticsService._();

  static FirebaseAnalytics? _analyticsInstance;
  static FirebaseAnalytics? get _analytics {
    try {
      if (Firebase.apps.isNotEmpty) {
        return _analyticsInstance ??= FirebaseAnalytics.instance;
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.log('FirebaseAnalytics instance unavailable: $e');
      }
    }
    return null;
  }

  static NavigatorObserver? _observerInstance;

  /// Returns navigation observer for automatic screen view logging.
  /// Falls back safely to a no-op NavigatorObserver if Firebase is unavailable.
  static NavigatorObserver get observer {
    try {
      final analytics = _analytics;
      if (analytics != null) {
        return _observerInstance ??=
            FirebaseAnalyticsObserver(analytics: analytics);
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.log('FirebaseAnalyticsObserver unavailable: $e');
      }
    }
    return NavigatorObserver();
  }

  /// Access raw instance if needed (may be null if Firebase is not initialized)
  static FirebaseAnalytics? get instance => _analytics;

  /// Log a screen view event
  static Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    try {
      await _analytics?.logScreenView(
        screenName: screenName,
        screenClass: screenClass ?? screenName,
      );
      if (kDebugMode) {
        Logger.log('📊 Analytics Screen View: $screenName');
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Failed to log screen view: $e');
      }
    }
  }

  /// Log a custom analytics event with safe parameter filtering (no PII/tokens)
  static Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    try {
      final sanitizedParams = _sanitizeParameters(parameters);
      await _analytics?.logEvent(
        name: name,
        parameters: sanitizedParams,
      );
      if (kDebugMode) {
        Logger.log('📊 Analytics Event: $name, Params: $sanitizedParams');
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Failed to log event $name: $e');
      }
    }
  }

  /// Set user ID for analytics tracking
  static Future<void> setUserId(String? userId) async {
    try {
      await _analytics?.setUserId(id: userId);
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Failed to set user ID in analytics: $e');
      }
    }
  }

  /// Set a user property
  static Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    try {
      await _analytics?.setUserProperty(name: name, value: value);
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Failed to set user property $name: $e');
      }
    }
  }

  /// Filter out any sensitive keys (token, password, auth, etc.)
  static Map<String, Object>? _sanitizeParameters(
      Map<String, Object>? parameters) {
    if (parameters == null) return null;
    final clean = <String, Object>{};
    for (final entry in parameters.entries) {
      final keyLower = entry.key.toLowerCase();
      if (keyLower.contains('token') ||
          keyLower.contains('password') ||
          keyLower.contains('auth') ||
          keyLower.contains('secret')) {
        continue; // Exclude sensitive parameters
      }
      clean[entry.key] = entry.value;
    }
    return clean;
  }
}
