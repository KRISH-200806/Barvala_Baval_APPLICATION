import 'package:flutter/foundation.dart';
import 'package:sabhaya_parivar/app/controllers/business_controller.dart';
import 'package:sabhaya_parivar/app/utils/helpers/cache/cache_options.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/storage/storage.dart';
import 'package:sabhaya_parivar/app/utils/service/notification_service/onesignal_service.dart';

/// Owns the signed-in session state on the device.
///
/// Every logout path (user logout, delete account, forced logout on 401)
/// must call [clearLocalSession], so the next user who signs in on this
/// phone never sees the previous user's data or inherits their loading state.
class SessionManager {
  SessionManager._();

  /// True when a member token is stored.
  static bool get hasSession {
    if (!getIt.isRegistered<SharedPreferences>()) return false;
    final token = getIt<SharedPreferences>().getToken;
    return token != null && token.isNotEmpty;
  }

  /// Clears tokens, cached responses and per-user controller state.
  /// Language and theme preferences are kept.
  static Future<void> clearLocalSession() async {
    final prefs = getIt<SharedPreferences>();

    final savedLanguage = prefs.getString('appLocal');
    final savedTheme = prefs.getString('themeMode');

    prefs.isLoggedIn = false;
    prefs.setToken = null;
    prefs.isAdmin = false;
    await prefs.clear();

    if (savedLanguage != null) {
      await prefs.setString('appLocal', savedLanguage);
    }
    if (savedTheme != null) {
      await prefs.setString('themeMode', savedTheme);
    }

    await _safe('Hive', () async => Prefobj.preferences?.clear());
    await _safe('HTTP cache', () async => cacheOption.store?.clean());
    OneSignalService.resetBackendSyncState();

    _resetControllers();
  }

  /// Drops the per-user controller singletons. The next screen that asks for
  /// one gets a fresh instance. Controllers are not disposed here, because
  /// screens that are still animating out may read their text controllers.
  static void _resetControllers() {
    if (getIt.isRegistered<HomeController>()) {
      _safeSync('HomeController', () {
        getIt<HomeController>().cancelPendingWork();
        getIt.resetLazySingleton<HomeController>();
      });
    }
    if (getIt.isRegistered<SettingController>()) {
      _safeSync('SettingController', () {
        getIt.resetLazySingleton<SettingController>();
      });
    }
    if (getIt.isRegistered<BusinessController>()) {
      _safeSync('BusinessController', () {
        getIt.resetLazySingleton<BusinessController>();
      });
    }
  }

  static Future<void> _safe(String name, Future<void> Function() step) async {
    try {
      await step();
    } catch (e) {
      if (kDebugMode) Logger.log('SessionManager: clearing $name failed: $e');
    }
  }

  static void _safeSync(String name, void Function() step) {
    try {
      step();
    } catch (e) {
      if (kDebugMode) Logger.log('SessionManager: resetting $name failed: $e');
    }
  }
}
