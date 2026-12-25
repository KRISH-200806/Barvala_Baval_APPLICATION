import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sabhaya_parivar/app/utils/helpers/logger.dart';
import 'package:sabhaya_parivar/app/utils/helpers/storage/storage.dart';
import 'package:sabhaya_parivar/app/utils/service/notification_service/onesignal_service.dart';

class PermissionService {
  // Request notification permission
  static Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    if (status.isGranted) {
      // Also request OneSignal permission if granted
      try {
        await OneSignal.Notifications.requestPermission(true);

        // Set app-level notification preference to enabled
        await Prefobj.preferences?.put(Prefkeys.NOTIFICATION_ENABLED, 'true');

        final onesignalId = await Prefobj.preferences?.get(
          Prefkeys.ONESIGNAL_ID,
        );
        if (onesignalId != null && onesignalId.isNotEmpty) {
          await OneSignalService.registerOneSignalPlayerId(onesignalId);
        } else {
          await OneSignalService.syncPlayerIdWithBackend();
        }
      } catch (e) {
        Logger.log('OneSignal permission request failed: $e');
      }
    }
    return status.isGranted;
  }

  static Future<void> checkNotificationPermissionOnce() async {
    // Check if we've already asked for permission in a previous session
    final hasAskedBefore =
        await Prefobj.preferences?.get(
          Prefkeys.NOTIFICATION_PERMISSION_ASKED,
        ) ==
        'true';

    if (!hasAskedBefore) {
      // First time asking - request permission
      final hasNotificationPermission =
          await PermissionService.isNotificationPermissionGranted();
      if (!hasNotificationPermission) {
        await PermissionService.requestNotificationPermission();
      }
      // Mark that we've asked for permission
      await Prefobj.preferences?.put(
        Prefkeys.NOTIFICATION_PERMISSION_ASKED,
        'true',
      );
    }
  }

  static Future<void> disableNotificationPermission() async {
    try {
      Logger.log('Disabling notification permission...');

      // Disable OneSignal notifications
      try {
        await OneSignal.User.pushSubscription.optOut();
        Logger.log('OneSignal disabled successfully');
      } catch (e) {
        Logger.log('Failed to disable OneSignal: $e');
        // Continue even if OneSignal fails
      }

      // Store app-level notification disabled preference
      await Prefobj.preferences?.put(Prefkeys.NOTIFICATION_ENABLED, 'false');
      Logger.log('Notification permission disabled');
    } catch (e) {
      Logger.log('Failed to disable notification permission: $e');
    }
  }

  // Enable notification permission (this will enable OneSignal notifications)
  static Future<bool> enableNotificationPermission() async {
    try {
      final status = await Permission.notification.request();
      if (status.isGranted) {
        Logger.log('Permission granted, enabling OneSignal...');
        try {
          await OneSignal.User.pushSubscription.optIn();
          Logger.log('OneSignal enabled successfully');
        } catch (e) {
          Logger.log('Failed to enable OneSignal: $e');
        }

        // Store app-level notification enabled preference
        await Prefobj.preferences?.put(Prefkeys.NOTIFICATION_ENABLED, 'true');

        return true;
      }
      return false;
    } catch (e) {
      Logger.log('Failed to enable notification permission: $e');
      return false;
    }
  }

  static Future<bool> isNotificationEnabled() async {
    try {
      final enabled = await Prefobj.preferences?.get(
        Prefkeys.NOTIFICATION_ENABLED,
      );
      return enabled == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Check if system notification permission is granted
  static Future<bool> isNotificationPermissionGranted() async {
    try {
      final status = await Permission.notification.status;
      return status.isGranted;
    } catch (e) {
      Logger.log('Failed to check notification permission: $e');
      return false;
    }
  }
}
