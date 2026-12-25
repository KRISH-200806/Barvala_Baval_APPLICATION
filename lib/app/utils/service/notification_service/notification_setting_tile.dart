// ignore_for_file: use_build_context_synchronously

import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/service/notification_service/permission_service.dart';
import 'package:sabhaya_parivar/app/ui/widgets/common_dialog_widget.dart';
import 'package:sabhaya_parivar/app/utils/helpers/storage/storage.dart';

/// Notification Setting Tile - Always Enabled
/// This widget automatically enables push notifications and shows them as always active.
/// No toggle switch - notifications are always on.
class NotificationSettingTile extends StatefulWidget {
  final String icon;
  final String label;
  final Color? backgroundColor;
  final Color? ovalColor;
  final Color? iconColor;
  final EdgeInsetsGeometry? iconPadding;

  const NotificationSettingTile({
    super.key,
    required this.icon,
    required this.label,
    this.backgroundColor,
    this.ovalColor,
    this.iconColor,
    this.iconPadding,
  });

  @override
  State<NotificationSettingTile> createState() =>
      _NotificationSettingTileState();
}

class _NotificationSettingTileState extends State<NotificationSettingTile>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Automatically enable notifications on init
    _autoEnableNotifications();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Ensure notifications stay enabled when app becomes active
    if (state == AppLifecycleState.resumed) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _autoEnableNotifications();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Theme.of(
              context,
            ).customColors.primaryColor!.withValues(alpha: 0.1),
          ),
          BoxShadow(
            color: Theme.of(context).customColors.white!,
            spreadRadius: -4.0,
            blurRadius: 10.0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.h,
            padding: widget.iconPadding ?? const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).customColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  offset: const Offset(0, 2),
                  color: Theme.of(
                    context,
                  ).customColors.greyBorder!.withValues(alpha: 0.08),
                  spreadRadius: 0,
                  blurRadius: 6,
                ),
              ],
            ),
            child: CustomImageView(
              imagePath: widget.icon,
              color:
                  widget.iconColor ?? Theme.of(context).customColors.greyBorder,
            ),
          ),
          Gap(12.w),
          Expanded(
            child: Text(
              widget.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color:
                    widget.iconColor ??
                    Theme.of(context).customColors.greyBorder,
              ),
            ),
          ),
          Gap(12.w),
          // Replace Switch with "Always On" indicator
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle,
                  size: 16.sp,
                  color: Theme.of(context).primaryColor,
                ),
                Gap(4.w),
                Text(
                  'Always On',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Automatically enable notifications - runs on init and app resume
  Future<void> _autoEnableNotifications() async {
    try {
      // Check if system permission is granted
      final isPermissionGranted =
          await PermissionService.isNotificationPermissionGranted();

      if (!isPermissionGranted) {
        // Request system permission if not granted
        final granted = await PermissionService.enableNotificationPermission();

        if (!granted) {
          // If user denied, show dialog to open settings
          if (mounted) {
            Future.delayed(const Duration(milliseconds: 300), () {
              if (mounted) {
                _showSettingsDialog();
              }
            });
          }
          return;
        }
      }

      // Always enable in app preferences
      await Prefobj.preferences?.put(Prefkeys.NOTIFICATION_ENABLED, 'true');

      // Opt-in to OneSignal
      try {
        await OneSignal.User.pushSubscription.optIn();
        Logger.log('✅ Notifications auto-enabled and always active');
      } catch (e) {
        Logger.log('OneSignal opt-in error: $e');
      }
    } catch (e) {
      Logger.log('Failed to auto-enable notifications: $e');
    }
  }

  void _showSettingsDialog() {
    if (!mounted) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) => CommonDialogWidget(
          title: 'Push Notifications Required',
          description:
              'This app requires push notifications to be enabled. Please allow notifications in your device settings to receive important updates.',
          confirmText: 'Open Settings',
          onConfirm: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
            // Add a small delay before opening settings
            Future.delayed(const Duration(milliseconds: 200), () {
              openAppSettings();
            });
          },
        ),
      );
    } catch (e) {
      Logger.log('Error showing settings dialog: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
