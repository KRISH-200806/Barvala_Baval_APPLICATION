import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/services/app_version_service.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class AppUpdateDialog extends StatelessWidget {
  final String currentVersion;
  final String newVersion;
  final bool isMandatory;
  final String? releaseNotes;
  final String? customStoreUrl;
  final String packageName;
  final VoidCallback? onDismiss;

  const AppUpdateDialog({
    super.key,
    required this.currentVersion,
    required this.newVersion,
    this.isMandatory = false,
    this.releaseNotes,
    this.customStoreUrl,
    required this.packageName,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final backgroundColor = isDark
        ? (Get.theme.customColors.black ?? const Color(0xFF202938))
        : (Get.theme.customColors.white ?? Colors.white);
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white70 : Colors.black54;

    return PopScope(
      canPop: !isMandatory,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && onDismiss != null) {
          onDismiss!();
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        elevation: 12,
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Icon Badge
              Container(
                width: 72.w,
                height: 72.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primaryColor.withValues(alpha: 0.15),
                      primaryColor.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Icon(
                    isMandatory
                        ? Icons.warning_amber_rounded
                        : Icons.system_update_rounded,
                    color: primaryColor,
                    size: 38.sp,
                  ),
                ),
              ),
              Gap(20.h),

              // 2. Title
              Text(
                isMandatory
                    ? (AppStrings.T.lbl_update_available == 'Update Available'
                        ? 'Update Required'
                        : 'અપડેટ જરૂરી છે')
                    : AppStrings.T.lbl_update_available,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  fontSize: 20.sp,
                ),
              ),
              Gap(10.h),

              // 3. Message
              Text(
                isMandatory
                    ? (AppStrings.T.lbl_new_version_available_msg.contains('કૃપા')
                        ? 'એપ્લિકેશનનો ઉપયોગ ચાલુ રાખવા માટે આ અપડેટ જરૂરી છે.'
                        : 'A mandatory update is required to continue using the application.')
                    : AppStrings.T.lbl_new_version_available_msg,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: subTextColor,
                  fontSize: 14.sp,
                  height: 1.4,
                ),
              ),

              // Release Notes if available
              if (releaseNotes != null && releaseNotes!.trim().isNotEmpty) ...[
                Gap(14.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    releaseNotes!.trim(),
                    textAlign: TextAlign.start,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subTextColor,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],

              Gap(22.h),

              // 4. Version Pill Comparison
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.black.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _VersionBadge(
                      label: AppStrings.T.lbl_current,
                      version: currentVersion,
                      isLatest: false,
                      subTextColor: subTextColor,
                      textColor: textColor,
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20.sp,
                      color: primaryColor,
                    ),
                    _VersionBadge(
                      label: AppStrings.T.lbl_latest,
                      version: newVersion,
                      isLatest: true,
                      subTextColor: subTextColor,
                      textColor: primaryColor,
                    ),
                  ],
                ),
              ),
              Gap(28.h),

              // 5. Action Buttons
              CustomElevatedButton(
                text: AppStrings.T.lbl_update_app,
                height: 48.h,
                onPressed: () async {
                  final success = await AppVersionService.launchAppStore(
                    customUrl: customStoreUrl,
                    packageName: packageName,
                  );
                  if (!success) {
                    Get.snackbar(
                      AppStrings.T.lbl_error,
                      AppStrings.T.lbl_could_not_open_play_store,
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  }
                },
              ),

              if (!isMandatory) ...[
                Gap(10.h),
                TextButton(
                  onPressed: () {
                    if (onDismiss != null) {
                      onDismiss!();
                    }
                    Get.back();
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
                  ),
                  child: Text(
                    AppStrings.T.lbl_cancel.isNotEmpty ? AppStrings.T.lbl_cancel : 'Later',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: subTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _VersionBadge extends StatelessWidget {
  final String label;
  final String version;
  final bool isLatest;
  final Color subTextColor;
  final Color textColor;

  const _VersionBadge({
    required this.label,
    required this.version,
    required this.isLatest,
    required this.subTextColor,
    required this.textColor,
  });

  String get _displayVersion {
    var clean = version.trim();
    if (clean.startsWith('v') || clean.startsWith('V')) {
      clean = clean.substring(1).trim();
    }
    if (clean.contains('+')) {
      clean = clean.split('+')[0].trim();
    }
    return clean;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            color: subTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        Gap(3.h),
        Text(
          _displayVersion,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: isLatest ? FontWeight.w700 : FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    );
  }
}
