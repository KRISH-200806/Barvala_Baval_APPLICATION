import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';

/// Centralized, safe snackbar / toast helper.
/// Uses Toastification to ensure thread-safe, non-crashing notifications
/// and prevents GetX's LateInitializationError on _animation.
class AppSnackbar {
  AppSnackbar._();

  /// Show an error message safely
  static void showError({
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (message.trim().isEmpty) return;
    try {
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.flatColored,
        title: title != null && title.trim().isNotEmpty
            ? Text(title, style: const TextStyle(fontWeight: FontWeight.w700))
            : null,
        description: Text(message),
        alignment: Alignment.topCenter,
        autoCloseDuration: duration,
        showProgressBar: false,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      );
    } catch (_) {
      try {
        if (Get.context != null) {
          ScaffoldMessenger.maybeOf(Get.context!)?.showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: const Color(0xFFDC2626),
              duration: duration,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } catch (_) {}
    }
  }

  /// Show a success message safely
  static void showSuccess({
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (message.trim().isEmpty) return;
    try {
      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.flatColored,
        title: title != null && title.trim().isNotEmpty
            ? Text(title, style: const TextStyle(fontWeight: FontWeight.w700))
            : null,
        description: Text(message),
        alignment: Alignment.topCenter,
        autoCloseDuration: duration,
        showProgressBar: false,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      );
    } catch (_) {
      try {
        if (Get.context != null) {
          ScaffoldMessenger.maybeOf(Get.context!)?.showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: const Color(0xFF28A928),
              duration: duration,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } catch (_) {}
    }
  }

  /// Show a warning or info message safely
  static void showWarning({
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (message.trim().isEmpty) return;
    try {
      toastification.show(
        type: ToastificationType.warning,
        style: ToastificationStyle.flatColored,
        title: title != null && title.trim().isNotEmpty
            ? Text(title, style: const TextStyle(fontWeight: FontWeight.w700))
            : null,
        description: Text(message),
        alignment: Alignment.topCenter,
        autoCloseDuration: duration,
        showProgressBar: false,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      );
    } catch (_) {
      try {
        if (Get.context != null) {
          ScaffoldMessenger.maybeOf(Get.context!)?.showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: const Color(0xFFF47716),
              duration: duration,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } catch (_) {}
    }
  }
}
