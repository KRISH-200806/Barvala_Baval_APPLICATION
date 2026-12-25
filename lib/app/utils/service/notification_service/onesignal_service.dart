import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:baravala_baval/app/utils/helpers/exporter.dart';
import 'package:baravala_baval/app/utils/helpers/storage/storage.dart';
import 'package:baravala_baval/app/data/apis/api_client/api_client.dart';
import 'package:baravala_baval/app/data/apis/api_endpoints/api_end_point.dart';

/// ValueNotifier to track if user is currently in chat/message screen
/// Used to suppress notifications when user is actively viewing messages
final ValueNotifier<bool> isMessageScreen = ValueNotifier<bool>(false);

class OneSignalService {
  static FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  /// Title|body of notifications shown recently in foreground, with the time shown.
  /// The same push can reach both the OneSignal listener and FirebaseMessaging.onMessage,
  /// and the backend can send the same message twice under different IDs.
  /// Background duplicates are handled natively in NotificationServiceExtension.kt.
  static final Map<String, DateTime> _recentNotifications = {};
  static const Duration _duplicateWindow = Duration(seconds: 10);

  // OneSignal App ID - Loaded from .env via ApiEndPoint
  static String get onesignalAppId => ApiEndPoint.onesignalAppId;

  /// Initialize OneSignal with the app ID
  static Future<void> initialize() async {
    if (_isInitialized) return;

    // Skip OneSignal initialization if App ID is not configured
    if (onesignalAppId == 'YOUR_ONESIGNAL_APP_ID' || onesignalAppId.isEmpty) {
      // Example/placeholder ID
      Logger.log('⚠️ OneSignal initialization skipped - App ID not configured');
      Logger.log('ℹ️  To enable OneSignal: Replace YOUR_ONESIGNAL_APP_ID or configure in .env');
      return; // IMPORTANT: Don't remove this - prevents errors when OneSignal is not configured
    }

    try {
      // Configure verbose debug logging for OneSignal in debug mode
      if (kDebugMode && ApiEndPoint.enableLogging) {
        OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
        OneSignal.Debug.setAlertLevel(OSLogLevel.none);
      }

      // Set app ID
      OneSignal.initialize(onesignalAppId);

      // Disable/pause OneSignal default In-App Message popups
      OneSignal.InAppMessages.paused(true);

      // Set up notification handlers
      _setupNotificationHandlers();

      // Ensure notification permission is requested/synced and opted in
      await OneSignal.Notifications.requestPermission(true);
      await OneSignal.User.pushSubscription.optIn();

      _isInitialized = true;
      Logger.log('OneSignal initialized successfully (In-App Messages disabled)');

      // Log subscription details after SDK has synced
      Future.delayed(const Duration(seconds: 2), () {
        final sub = OneSignal.User.pushSubscription;
        Logger.log('📱 [OneSignal Status] ID: ${sub.id} | PushToken: ${sub.token} | OptedIn: ${sub.optedIn} | Permission: ${OneSignal.Notifications.permission}');
      });
    } catch (e) {
      Logger.log('OneSignal initialization failed: $e');
    }
  }

  /// Set up notification event handlers
  static void _setupNotificationHandlers() {
    // Handle notification received while app is in foreground
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      // PREVENT OneSignal's default notification (bell icon) from showing
      // This MUST be called immediately at the start of the listener
      event.preventDefault();

      final notification = event.notification;
      Logger.log('🔔 [OneSignal] Foreground notification received:');
      Logger.log('   Notification ID: ${notification.notificationId}');
      Logger.log('   Title: ${notification.title}');
      Logger.log('   Body: ${notification.body}');
      Logger.log('   Sound: ${notification.sound}');
      Logger.log('   Launch URL: ${notification.launchUrl}');
      Logger.log('   Additional Data: ${notification.additionalData}');
      Logger.log('   Raw Payload: ${notification.rawPayload}');

      // Suppress further if user opted-out
      final bool isOptedIn = OneSignal.User.pushSubscription.optedIn == true;
      if (!isOptedIn) {
        Logger.log('⚠️ [OneSignal] Notification suppressed - user opted-out');
        return;
      }

      // Show our custom local notification (with app icon) instead
      _showInAppNotification(notification);
    });

    // Handle notification opened / clicked
    OneSignal.Notifications.addClickListener((event) {
      final notification = event.notification;
      Logger.log('👆 [OneSignal] Notification clicked / opened:');
      Logger.log('   Notification ID: ${notification.notificationId}');
      Logger.log('   Title: ${notification.title}');
      Logger.log('   Body: ${notification.body}');
      Logger.log('   Action ID: ${event.result.actionId}');
      Logger.log('   URL: ${event.result.url}');
      Logger.log('   Additional Data: ${notification.additionalData}');
      Logger.log('   Raw Payload: ${notification.rawPayload}');
    });

    // Handle permission changes
    OneSignal.Notifications.addPermissionObserver((state) {
      Logger.log('🛡️ [OneSignal] Permission changed: granted=$state');
      if (state) {
        syncPlayerIdWithBackend();
      }
    });

    // Handle subscription changes
    OneSignal.User.pushSubscription.addObserver((state) {
      final id = state.current.id;
      final token = state.current.token;
      final optedIn = state.current.optedIn;
      Logger.log('📡 [OneSignal] Subscription changed: id=$id, pushToken=$token, optedIn=$optedIn');
      if (id != null && id.isNotEmpty) {
        Prefobj.preferences?.put(Prefkeys.ONESIGNAL_ID, id);
        final authToken = getIt<SharedPreferences>().getToken;
        if (authToken != null && authToken.isNotEmpty) {
          _registerOneSignalPlayerId(id);
        }
      }
    });
  }

  /// Show in-app notification when app is in foreground
  /// IMPORTANT: The app must ring out when a trip (order) comes.
  /// Notification sound (Unique and distinct for Baravala Baval Only) is very important and needed.
  static void _showInAppNotification(OSNotification notification) {
    Logger.log('🔔 [OneSignal] Showing in-app notification: ${notification.title}');
    Logger.log('   Body: ${notification.body}');
    Logger.log('   Data: ${notification.additionalData}');

    // Convert OneSignal notification to local notification format for sound
    final notificationData = <String, dynamic>{
      'title': notification.title ?? 'Notification',
      'message': notification.body ?? '',
      'type': notification.additionalData?['type'] ?? '',
    };

    // Add any additional data that might indicate it's a trip notification
    if (notification.additionalData != null) {
      notificationData.addAll(notification.additionalData!);
    }

    // Show local notification with sound for trip notifications
    showLocalNotification(notificationData, notificationId: notification.notificationId);
  }

  // /// Handle notification click/tap
  // static void _handleNotificationClick(OSNotification notification) {
  //   final additionalData = notification.additionalData;

  //   if (additionalData != null) {
  //     // Handle different notification types based on additional data
  //     final type = additionalData['type'] as String?;
  //     final data = additionalData['data'] as Map<String, dynamic>?;

  //     switch (type) {
  //       case 'ride_request':
  //         _handleRideRequestNotification(data);
  //         break;
  //       case 'ride_update':
  //         _handleRideUpdateNotification(data);
  //         break;
  //       case 'general':
  //         _handleGeneralNotification(data);
  //         break;
  //       default:
  //         Logger.log('Unknown notification type: $type');
  //     }
  //   }
  // }

  /// Handle ride request notifications
  // static void _handleRideRequestNotification(Map<String, dynamic>? data) {
  //   if (data != null) {
  //     final rideId = data['ride_id'] as String?;
  //     Logger.log('Handling ride request notification for ride: $rideId');
  //     // Navigate to ride request screen or update UI
  //   }
  // }

  // /// Handle ride update notifications
  // static void _handleRideUpdateNotification(Map<String, dynamic>? data) {
  //   if (data != null) {
  //     final rideId = data['ride_id'] as String?;
  //     final status = data['status'] as String?;
  //     Logger.log('Handling ride update notification for ride: $rideId, status: $status');
  //     // Navigate to ride details or update UI
  //   }
  // }

  // /// Handle general notifications
  // static void _handleGeneralNotification(Map<String, dynamic>? data) {
  //   Logger.log('Handling general notification');
  // }

  static Future<void> logout() async {
    try {
      OneSignal.logout();
      Logger.log('OneSignal logout successful');
    } catch (e) {
      Logger.log('Failed to logout from OneSignal: $e');
    }
  }

  /// Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    try {
      final permission = OneSignal.Notifications.permission;
      return permission;
    } catch (e) {
      Logger.log('Failed to check OneSignal notification permission: $e');
      return false;
    }
  }

  // static Future<bool> requestNotificationPermission() async {
  //   try {
  //     return await OneSignal.Notifications.requestPermission(true);
  //   } catch (e) {
  //     Logger.log('Failed to request OneSignal notification permission: $e');
  //     return false;
  //   }
  // }

  static Future<String?> getOrWaitForPlayerId({Duration timeout = const Duration(seconds: 10)}) async {
    try {
      String? id = OneSignal.User.pushSubscription.id;
      if (id != null && id.isNotEmpty) return id;

      const int intervalMs = 300;
      int waited = 0;
      while (waited < timeout.inMilliseconds) {
        await Future.delayed(const Duration(milliseconds: intervalMs));
        waited += intervalMs;
        id = OneSignal.User.pushSubscription.id;
        if (id != null && id.isNotEmpty) {
          return id;
        }
      }
      return null;
    } catch (e) {
      Logger.log('Error while waiting for OneSignal player ID: $e');
      return null;
    }
  }

  /// "token|playerId" last sent to the backend. The same pair is not sent
  /// again: Home used to post it on every rebuild.
  static String? _lastSyncedKey;
  static Future<void>? _syncInFlight;

  /// Call on logout, so the next user's ID is sent after their login.
  static void resetBackendSyncState() {
    _lastSyncedKey = null;
  }

  static Future<void> _registerOneSignalPlayerId(String playerId) async {
    try {
      if (playerId.isEmpty) return;
      final token = getIt<SharedPreferences>().getToken;
      if (token == null || token.isEmpty) {
        Logger.log('⚠️ Skip OneSignal API: User not authenticated yet');
        return;
      }
      final syncKey = '$token|$playerId';
      if (_lastSyncedKey == syncKey) return;
      final inFlight = _syncInFlight;
      if (inFlight != null) {
        await inFlight;
        if (_lastSyncedKey == syncKey) return;
      }
      final future = _postPlayerId(playerId, syncKey);
      _syncInFlight = future;
      try {
        await future;
      } finally {
        if (identical(_syncInFlight, future)) _syncInFlight = null;
      }
    } catch (e) {
      Logger.log('❌ Failed to register OneSignal player ID: $e');
    }
  }

  static Future<void> _postPlayerId(String playerId, String syncKey) async {
    try {
      final apiClient = ApiClient();
      final url = ApiEndPoint.baseUrl + ApiEndPoint.oneSignalId;
      Logger.log('📤 Sending OneSignal ID to API: $url (ID: $playerId)');
      final response = await apiClient.buildRequest(
        RequestType.POST,
        url,
        data: {'onesignal_id': playerId, 'onesignal_player': playerId},
        withoutMessage: true,
      );
      _lastSyncedKey = syncKey;
      Logger.log('✅ OneSignal player ID registered successfully on server: $response');
    } catch (e) {
      Logger.log('❌ Failed to register OneSignal player ID: $e');
    }
  }

  static Future<void> registerOneSignalPlayerId(String playerId) async {
    if (playerId.isNotEmpty) {
      await _registerOneSignalPlayerId(playerId);
    }
  }

  /// Syncs player ID with backend on demand
  static Future<void> syncPlayerIdWithBackend() async {
    try {
      final token = getIt<SharedPreferences>().getToken;
      if (token == null || token.isEmpty) {
        Logger.log('⚠️ OneSignal sync skipped - user not logged in');
        return;
      }

      // 1. Try to get ID directly from active OneSignal instance
      String? playerId = OneSignal.User.pushSubscription.id;

      // 2. Fallback to Hive storage
      if (playerId == null || playerId.isEmpty) {
        playerId = Prefobj.preferences?.get(Prefkeys.ONESIGNAL_ID) as String?;
      }

      // 3. Fallback to waiting for ID
      if (playerId == null || playerId.isEmpty) {
        playerId = await getOrWaitForPlayerId(timeout: const Duration(seconds: 5));
      }

      if (playerId != null && playerId.isNotEmpty) {
        await Prefobj.preferences?.put(Prefkeys.ONESIGNAL_ID, playerId);
        await _registerOneSignalPlayerId(playerId);
      } else {
        Logger.log('⚠️ OneSignal ID not available to sync');
      }
    } catch (e) {
      Logger.log('Error syncing OneSignal ID: $e');
    }
  }

  static Future<void> initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );

    // iOS requires explicit initialization settings, otherwise the plugin throws:
    // "iOS settings must be set when targeting iOS platform."
    const DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        Logger.log("Notification clicked: ${response.payload}");
      },
    );

    // Create notification channel for all notifications with sound
    await _createNotificationChannels();
  }

  /// Create notification channel for all notifications with sound
  static Future<void> _createNotificationChannels() async {
    // High-priority channel for all notifications with custom sound
    const AndroidNotificationChannel notificationChannel = AndroidNotificationChannel(
      'Sabahaya Privar',
      'Sabahaya Privar Notifications',
      description: 'Notifications for Sabahaya Privar app',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    final androidImplementation = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await androidImplementation?.createNotificationChannel(notificationChannel);
  }

  /// Show local notification with sound for all notifications
  /// IMPORTANT: Notification sound (Unique and distinct for Baravala Baval Only) is very important and needed.
  static Future<void> showLocalNotification(Map<String, dynamic> response, {String? notificationId}) async {
    try {
      final title = response['title'] ?? 'No Title';
      final subtitle = response['message'] ?? 'No Message';

      final now = DateTime.now();
      _recentNotifications.removeWhere((_, shownAt) => now.difference(shownAt) > _duplicateWindow);
      final key = '$title|$subtitle';
      if (_recentNotifications.containsKey(key)) {
        Logger.log('⚠️ [LocalNotification] Duplicate notification skipped: $key');
        return;
      }
      _recentNotifications[key] = now;

      Logger.log("📢 [LocalNotification] Displaying notification: Title='$title', Subtitle='$subtitle', ID='$notificationId', Data=$response");

      // Use high priority channel for all notifications with sound
      const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'Sabahaya Privar',
        'Sabahaya Privar Notifications',
        channelDescription: 'Notifications for Sabahaya Privar app',
        importance: Importance.high,
        priority: Priority.high,
        ticker: 'ticker',
        icon: '@drawable/ic_notification', // App launcher icon
        playSound: true, // Enable sound for all notifications
        enableVibration: true, // Enable vibration for all notifications
        onlyAlertOnce: false, // Allow multiple alerts
        enableLights: true,
        color: Color.fromARGB(255, 0, 0, 0),
      );

      const DarwinNotificationDetails iosPlatformChannelSpecifics = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.active,
      );

      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iosPlatformChannelSpecifics,
      );

      await flutterLocalNotificationsPlugin.show(
        // Unique ID per push so a new notification doesn't replace the previous one
        (notificationId?.hashCode ?? 0) & 0x7fffffff,
        title,
        subtitle,
        platformChannelSpecifics,
      );
    } catch (e) {
      Logger.log('Error showing local notification: $e');
    }
  }
}
