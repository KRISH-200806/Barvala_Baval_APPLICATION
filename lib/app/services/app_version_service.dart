import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sabhaya_parivar/app/data/apis/repository/app_version_repository.dart';
import 'package:sabhaya_parivar/app/data/models/app_version/app_version_model.dart';
import 'package:sabhaya_parivar/app/ui/widgets/app_update_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

class AppVersionService {
  AppVersionService._();

  static const String defaultAndroidPackageName = 'com.sabhayaparivar.app';
  static const String defaultIosAppStoreUrl =
      'https://apps.apple.com/app/sabhaya-parivar/id6796228814';

  static bool _hasDismissedFlexibleUpdateThisSession = false;
  static bool _isDialogOpen = false;

  /// Check if flexible update was dismissed during the current session
  static bool get hasDismissedFlexibleUpdateThisSession =>
      _hasDismissedFlexibleUpdateThisSession;

  /// Reset session dismissal (e.g. for testing or manual check in settings)
  static void resetSessionDismissal() {
    _hasDismissedFlexibleUpdateThisSession = false;
  }

  /// Mark flexible update as dismissed for this session
  static void markDismissedThisSession() {
    _hasDismissedFlexibleUpdateThisSession = true;
  }

  /// Check app version against backend and display update dialog if necessary.
  ///
  /// [context] is optional and will default to [Get.context] or [Get.overlayContext].
  /// [forceCheck] ignores previous flexible dismissals (useful for manual "Check for Updates" buttons).
  static Future<bool> checkAndShowUpdateDialog({
    BuildContext? context,
    bool forceCheck = false,
    AppVersionRepository? repository,
  }) async {
    // 1. Web Safe Guard
    if (kIsWeb) {
      Get.log("ℹ️ [AppVersionService] Skipped version check on Web.");
      return false;
    }

    // Prevent stacking duplicate dialogs
    if (_isDialogOpen) {
      Get.log("ℹ️ [AppVersionService] Update dialog is already open.");
      return false;
    }

    try {
      final repo = repository ?? AppVersionRepository();
      final packageInfo = await PackageInfo.fromPlatform();

      final String installedVersion = packageInfo.version;
      final String installedBuildNumber = packageInfo.buildNumber;
      final String installedFullVersion = installedBuildNumber.isNotEmpty
          ? "$installedVersion+$installedBuildNumber"
          : installedVersion;

      final AppVersionModel? versionModel = await repo.getAppVersion();
      if (versionModel == null || versionModel.version.trim().isEmpty) {
        Get.log("ℹ️ [AppVersionService] No valid version response from server.");
        return false;
      }

      final String serverVersion = versionModel.version.trim();
      final bool needsUpdate = isServerVersionNewer(installedFullVersion, serverVersion);

      Get.log(
        "📱 [AppVersionService] Installed: $installedFullVersion | Server: $serverVersion | NeedsUpdate: $needsUpdate | Mandatory: ${versionModel.isMandatory}",
      );

      if (!needsUpdate) {
        return false;
      }

      // Check session dismissal for flexible updates
      if (!versionModel.isMandatory &&
          _hasDismissedFlexibleUpdateThisSession &&
          !forceCheck) {
        Get.log("ℹ️ [AppVersionService] Flexible update already dismissed this session.");
        return false;
      }

      _isDialogOpen = true;

      // Show dialog via GetX or standard showDialog
      await Get.dialog(
        AppUpdateDialog(
          currentVersion: installedVersion,
          newVersion: serverVersion,
          isMandatory: versionModel.isMandatory,
          releaseNotes: versionModel.releaseNotes,
          customStoreUrl: versionModel.storeUrl,
          packageName: packageInfo.packageName.isNotEmpty
              ? packageInfo.packageName
              : defaultAndroidPackageName,
          onDismiss: () {
            markDismissedThisSession();
            _isDialogOpen = false;
          },
        ),
        barrierDismissible: !versionModel.isMandatory,
      );

      _isDialogOpen = false;
      return true;
    } catch (e, stack) {
      Get.log("❌ [AppVersionService] Error checking app version: $e\n$stack");
      _isDialogOpen = false;
      return false;
    }
  }

  /// Robust Semantic Version Comparison with build number support.
  /// Returns `true` if and only if [serverVersion] is strictly newer than [installedVersion].
  ///
  /// Supports formats like:
  /// - "1.0.1" vs "1.0.2" -> true
  /// - "1.0.1+5" vs "1.0.1+6" -> true
  /// - "v1.2.0" vs "1.2.1" -> true
  /// - "1.0.1" vs "1.0.1" -> false
  /// - "1.1.0" vs "1.0.9+99" -> false
  static bool isServerVersionNewer(String installedVersion, String serverVersion) {
    if (installedVersion.trim().isEmpty || serverVersion.trim().isEmpty) {
      return false;
    }

    try {
      final parsedInstalled = _parseVersion(installedVersion);
      final parsedServer = _parseVersion(serverVersion);

      // 1. Compare SemVer components (Major, Minor, Patch)
      final maxLen = parsedInstalled.semverParts.length > parsedServer.semverParts.length
          ? parsedInstalled.semverParts.length
          : parsedServer.semverParts.length;

      for (int i = 0; i < maxLen; i++) {
        final instPart = i < parsedInstalled.semverParts.length
            ? parsedInstalled.semverParts[i]
            : 0;
        final srvPart = i < parsedServer.semverParts.length
            ? parsedServer.semverParts[i]
            : 0;

        if (srvPart > instPart) return true;
        if (srvPart < instPart) return false;
      }

      // 2. If SemVer numbers are completely equal, compare Build Number (if present)
      if (parsedServer.buildNumber != null && parsedInstalled.buildNumber != null) {
        return parsedServer.buildNumber! > parsedInstalled.buildNumber!;
      }

      // If server has a build number and installed does not (or is 0)
      if (parsedServer.buildNumber != null && parsedServer.buildNumber! > 0 && parsedInstalled.buildNumber == null) {
        return true;
      }

      return false;
    } catch (e) {
      Get.log("⚠️ [AppVersionService] Error parsing versions ('$installedVersion', '$serverVersion'): $e");
      return false;
    }
  }

  static _ParsedVersion _parseVersion(String raw) {
    // Strip leading 'v' / 'V' and whitespace
    var clean = raw.trim();
    if (clean.startsWith('v') || clean.startsWith('V')) {
      clean = clean.substring(1).trim();
    }

    // Split build number separated by '+' or '-'
    String semverStr = clean;
    int? buildNumber;

    if (clean.contains('+')) {
      final parts = clean.split('+');
      semverStr = parts[0];
      if (parts.length > 1) {
        buildNumber = int.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), ''));
      }
    } else if (clean.contains('-')) {
      final parts = clean.split('-');
      semverStr = parts[0];
      if (parts.length > 1) {
        buildNumber = int.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), ''));
      }
    }

    final semverParts = semverStr
        .split('.')
        .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();

    return _ParsedVersion(semverParts, buildNumber);
  }

  /// Launch Google Play Store or Apple App Store with native scheme + web fallback
  static Future<bool> launchAppStore({
    String? customUrl,
    String? packageName,
  }) async {
    if (kIsWeb) return false;

    final String pkg = (packageName != null && packageName.isNotEmpty)
        ? packageName
        : defaultAndroidPackageName;

    try {
      if (Platform.isAndroid) {
        final marketUri = Uri.parse("market://details?id=$pkg");
        final playStoreWebUri = Uri.parse(
          customUrl ?? "https://play.google.com/store/apps/details?id=$pkg",
        );

        if (await canLaunchUrl(marketUri)) {
          return await launchUrl(marketUri, mode: LaunchMode.externalApplication);
        } else if (await canLaunchUrl(playStoreWebUri)) {
          return await launchUrl(playStoreWebUri, mode: LaunchMode.externalApplication);
        }
      } else if (Platform.isIOS) {
        final iosUri = Uri.parse(
          customUrl ?? defaultIosAppStoreUrl,
        );

        if (await canLaunchUrl(iosUri)) {
          return await launchUrl(iosUri, mode: LaunchMode.externalApplication);
        }
      }
      return false;
    } catch (e) {
      Get.log("❌ [AppVersionService] Failed to launch store URL: $e");
      return false;
    }
  }
}

class _ParsedVersion {
  final List<int> semverParts;
  final int? buildNumber;

  _ParsedVersion(this.semverParts, this.buildNumber);
}
