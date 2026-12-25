import 'dart:async';
import 'package:sabhaya_parivar/app/utils/helpers/Interceptor/token_interceptor.dart';
import 'package:sabhaya_parivar/app/utils/helpers/cache/cache_options.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/injectable/injectable.config.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart' as i;
import 'package:sabhaya_parivar/app/utils/helpers/storage/storage.dart';
import 'package:sabhaya_parivar/app/utils/service/notification_service/onesignal_service.dart';
import 'package:sabhaya_parivar/app/utils/service/notification_service/permission_service.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

final getIt = GetIt.instance;

@i.injectableInit
void configuration({required Widget myApp}) {
  runZonedGuarded(
    () async {
      final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

      // Preserve native splash until Flutter's first frame is painted in SplashPage
      FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

      try {
        await dotenv.load(fileName: ".env");
        if (kDebugMode) {
          Logger.log('✅ Environment (.env) Loaded');
        }
      } catch (e) {
        if (kDebugMode) {
          Logger.log('⚠️ Environment load failed: $e');
        }
      }

      // Fast local Firebase Core + Crashlytics with timeout so runApp is never blocked
      await _startupStep(
        'Firebase Core',
        () => FirebaseService.initializeCore().timeout(
          const Duration(seconds: 4),
        ),
      );

      // Orientation setting
      await _startupStep(
        'Orientation',
        () => SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
        ]),
      );

      // Fast local Hive storage with timeout
      await _startupStep(
        'Hive Storage',
        () => Prefobj.init().timeout(const Duration(seconds: 4)),
      );

      // Fast local dependency injection with timeout
      await _startupStep('Dependency Injection', () async {
        await getIt.init().timeout(const Duration(seconds: 4));

        if (kDebugMode) {
          getIt<Dio>().interceptors.add(PrettyDioLogger());
        }

        getIt<Dio>().interceptors
          ..add(TokenInterceptor(dio: getIt<Dio>()))
          ..add(DioCacheInterceptor(options: cacheOption))
          ..add(
            RetryInterceptor(
              dio: getIt<Dio>(),
              retries: 2,
              retryDelays: const [Duration(seconds: 1), Duration(seconds: 3)],
              retryEvaluator: _retryOnlySafeRequests,
            ),
          );
      });

      if (kDebugMode) {
        Logger.log(
          '✅ Synchronous bootstrap complete - Launching UI immediately',
        );
      }

      // Launch UI immediately so Flutter displays SplashPage with logo and animated gradient loading bar!
      runApp(myApp);

      // Initialize background services asynchronously without blocking UI startup
      unawaited(_initBackgroundServices());
    },
    (error, stack) {
      if (kDebugMode) {
        Logger.log('Unhandled error in runZonedGuarded: $error\n$stack');
      }
      // Release builds have no console, so report to Crashlytics
      FirebaseService.recordError(error, stack, reason: 'runZonedGuarded');
    },
  );
}

final _defaultRetryEvaluator = DefaultRetryEvaluator(defaultRetryableStatuses);

/// Retries only GET requests. Retrying POST/PUT/DELETE after a timeout can run
/// the action twice on the server (for example a duplicate registration).
FutureOr<bool> _retryOnlySafeRequests(DioException error, int attempt) {
  if (error.requestOptions.method.toUpperCase() != 'GET') return false;
  return _defaultRetryEvaluator.evaluate(error, attempt);
}

/// Runs one startup step. A failure is logged and reported to Crashlytics
/// instead of escaping, so runApp is always reached.
Future<void> _startupStep(String name, Future<void> Function() step) async {
  try {
    await step();
    if (kDebugMode) {
      Logger.log('✅ $name Initialized');
    }
  } catch (e, stack) {
    if (kDebugMode) {
      Logger.log('❌ $name failed: $e\n$stack');
    }
    FirebaseService.recordError(e, stack, reason: 'Startup: $name');
  }
}

Future<void> _initBackgroundServices() async {
  // OneSignal notification service - initialize early so APNs listeners are hooked immediately
  try {
    await OneSignalService.initialize();
    await OneSignalService.initializeNotifications();
    if (kDebugMode) {
      Logger.log('✅ OneSignal Notification Service Initialized');
    }
  } catch (e) {
    if (kDebugMode) {
      Logger.log('⚠️ OneSignal initialization error (skipped): $e');
    }
  }

  // Firebase Cloud Messaging
  await FirebaseService.initializeMessaging();

  // Check notification permission on launch
  try {
    await PermissionService.checkNotificationPermissionOnce();
    if (kDebugMode) {
      Logger.log('✅ Notification permission checked');
    }
  } catch (e) {
    if (kDebugMode) {
      Logger.log('⚠️ Notification permission check skipped: $e');
    }
  }

  // Get and store OneSignal ID asynchronously
  try {
    final onesignalId = await OneSignalService.getOrWaitForPlayerId(
      timeout: const Duration(seconds: 15),
    );
    if (onesignalId != null && onesignalId.isNotEmpty) {
      await Prefobj.preferences?.put(Prefkeys.ONESIGNAL_ID, onesignalId);
      if (kDebugMode) {
        Logger.log('✅ OneSignal ID stored: $onesignalId');
      }
    }
  } catch (e) {
    if (kDebugMode) {
      Logger.log('⚠️ Failed to get OneSignal ID: $e');
    }
  }
}
