import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:sabhaya_parivar/app/utils/helpers/logger.dart';
import 'package:sabhaya_parivar/app/utils/service/notification_service/onesignal_service.dart';
import 'package:sabhaya_parivar/firebase_options.dart';

/// Firebase background message handler - must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if needed (for background messages)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (kDebugMode) {
    Logger.log('🔥 Firebase Background Message: ${message.messageId}');
    Logger.log('   Title: ${message.notification?.title}');
    Logger.log('   Body: ${message.notification?.body}');
    Logger.log('   Data: ${message.data}');
  }
}

/// Firebase Service for managing Firebase Core, Crashlytics, and Cloud Messaging.
/// Complies with `.agents/rules/production-security-logging.md` and `.agents/rules/store-compliance.md`.
class FirebaseService {
  static FirebaseMessaging? _messaging;
  static String? _fcmToken;

  /// Initialize Firebase Core and Crashlytics (fast local setup needed before runApp)
  static Future<void> initializeCore() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      if (kDebugMode) {
        Logger.log('✅ Firebase Core Initialized');
      }

      await _initializeCrashlytics();
    } catch (e, stackTrace) {
      if (kDebugMode) {
        Logger.log('❌ Firebase Core initialization error: $e');
        Logger.log('Stack trace: $stackTrace');
      }
    }
  }

  /// Initialize Firebase Cloud Messaging (can run asynchronously in background)
  static Future<void> initializeMessaging() async {
    try {
      _messaging = FirebaseMessaging.instance;

      // Set up background message handler
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // Request notification permissions (iOS and Android 13+)
      await _requestNotificationPermissions();

      // Get FCM Token
      await _getFcmToken();

      // Set up foreground message handler
      _setupForegroundMessageHandler();

      // Set up notification opened handler
      _setupNotificationOpenedHandler();

      if (kDebugMode) {
        Logger.log('✅ Firebase Messaging Initialized');
      }
    } catch (e, stackTrace) {
      if (kDebugMode) {
        Logger.log('❌ Firebase Messaging initialization error: $e');
        Logger.log('Stack trace: $stackTrace');
      }
    }
  }

  /// Initialize Firebase Core, Crashlytics, and Messaging
  static Future<void> initialize() async {
    await initializeCore();
    await initializeMessaging();
  }

  /// Configure Firebase Crashlytics handlers and collection
  static Future<void> _initializeCrashlytics() async {
    try {
      // Enable Crashlytics collection (automatically in release, toggleable in debug)
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

      // Pass all uncaught "fatal" errors from the framework to Crashlytics
      FlutterError.onError = (FlutterErrorDetails errorDetails) {
        FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
        if (kDebugMode) {
          FlutterError.presentError(errorDetails);
        }
      };

      // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      if (kDebugMode) {
        Logger.log('✅ Firebase Crashlytics Initialized');
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Failed to initialize Crashlytics: $e');
      }
    }
  }

  /// Manually record a non-fatal error in Crashlytics
  static Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    bool fatal = false,
  }) async {
    try {
      await FirebaseCrashlytics.instance.recordError(
        exception,
        stack,
        reason: reason,
        fatal: fatal,
      );
    } catch (_) {}
  }

  /// Log a custom breadcrumb to Crashlytics (without sensitive PII or tokens)
  static Future<void> logCrashlytics(String message) async {
    try {
      await FirebaseCrashlytics.instance.log(message);
    } catch (_) {}
  }

  /// Set custom key in Crashlytics (filtered against tokens/passwords)
  static Future<void> setCrashlyticsCustomKey(String key, Object value) async {
    try {
      final keyLower = key.toLowerCase();
      if (keyLower.contains('token') ||
          keyLower.contains('password') ||
          keyLower.contains('auth')) {
        return;
      }
      await FirebaseCrashlytics.instance.setCustomKey(key, value);
    } catch (_) {}
  }

  /// Request notification permissions
  static Future<void> _requestNotificationPermissions() async {
    try {
      final settings = await _messaging?.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (kDebugMode) {
        Logger.log(
          '📱 Notification permission status: ${settings?.authorizationStatus}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Error requesting notification permissions: $e');
      }
    }
  }

  /// Get FCM Token
  static Future<String?> _getFcmToken() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        String? apnsToken = await _messaging?.getAPNSToken();
        int attempts = 0;
        while (apnsToken == null && attempts < 5) {
          await Future.delayed(const Duration(seconds: 1));
          apnsToken = await _messaging?.getAPNSToken();
          attempts++;
        }
        if (kDebugMode) {
          if (apnsToken != null) {
            Logger.log('🍎 APNS Token obtained');
          } else {
            Logger.log('⚠️ APNS Token not received from Apple yet');
          }
        }
      }

      _fcmToken = await _messaging?.getToken();

      if (kDebugMode && _fcmToken != null) {
        Logger.log('🔑 FCM Token: $_fcmToken');
      }

      // Listen for token refresh
      _messaging?.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        if (kDebugMode) {
          Logger.log('🔄 FCM Token Refreshed: $newToken');
        }
      });

      return _fcmToken;
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Error getting FCM token: $e');
      }
      return null;
    }
  }

  /// Get current FCM Token
  static String? get fcmToken => _fcmToken;

  /// Get FCM Token (async version)
  static Future<String?> getFcmToken() async {
    if (_fcmToken != null) return _fcmToken;
    return await _getFcmToken();
  }

  /// Set up foreground message handler
  static void _setupForegroundMessageHandler() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        Logger.log('🔔 Foreground Message Received:');
        Logger.log('   Title: ${message.notification?.title}');
        Logger.log('   Body: ${message.notification?.body}');
        Logger.log('   Data: ${message.data}');
      }

      // Handle foreground notification display here
      _handleForegroundMessage(message);
    });
  }

  /// Handle foreground message (show local notification, etc.)
  /// OneSignal pushes arrive as data-only FCM messages: title in `title`,
  /// body in `alert`, OneSignal notification ID in `custom.i`.
  static void _handleForegroundMessage(RemoteMessage message) {
    final data = message.data;
    final title = message.notification?.title ?? data['title'];
    final body =
        message.notification?.body ??
        data['alert'] ??
        data['body'] ??
        data['message'];

    // Silent data message, nothing to display
    if (title == null && body == null) return;

    if (kDebugMode) {
      Logger.log('📬 Notification: $title - $body');
    }

    OneSignalService.showLocalNotification({
      'title': title ?? 'Notification',
      'message': body ?? '',
    }, notificationId: _oneSignalNotificationId(data) ?? message.messageId);
  }

  /// Extract OneSignal notification ID from `custom` (JSON string on Android, map on iOS)
  static String? _oneSignalNotificationId(Map<String, dynamic> data) {
    try {
      var custom = data['custom'];
      if (custom is String) custom = jsonDecode(custom);
      if (custom is Map) return custom['i']?.toString();
    } catch (_) {}
    return null;
  }

  /// Set up notification opened handler
  static void _setupNotificationOpenedHandler() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        Logger.log('📱 App opened from notification:');
        Logger.log('   Title: ${message.notification?.title}');
        Logger.log('   Data: ${message.data}');
      }

      _handleNotificationNavigation(message);
    });

    _checkInitialMessage();
  }

  /// Check for initial message (app opened from terminated state)
  static Future<void> _checkInitialMessage() async {
    try {
      final initialMessage = await _messaging?.getInitialMessage();

      if (initialMessage != null) {
        if (kDebugMode) {
          Logger.log('📱 App opened from terminated state via notification:');
          Logger.log('   Title: ${initialMessage.notification?.title}');
          Logger.log('   Data: ${initialMessage.data}');
        }

        _handleNotificationNavigation(initialMessage);
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Error checking initial message: $e');
      }
    }
  }

  /// Handle navigation from notification
  static void _handleNotificationNavigation(RemoteMessage message) {
    final data = message.data;
    if (data.isNotEmpty) {
      if (kDebugMode) {
        Logger.log('🧭 Navigation data: $data');
      }
    }
  }

  /// Subscribe to a topic
  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging?.subscribeToTopic(topic);
      if (kDebugMode) {
        Logger.log('✅ Subscribed to topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Error subscribing to topic $topic: $e');
      }
    }
  }

  /// Unsubscribe from a topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging?.unsubscribeFromTopic(topic);
      if (kDebugMode) {
        Logger.log('✅ Unsubscribed from topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.log('⚠️ Error unsubscribing from topic $topic: $e');
      }
    }
  }
}
