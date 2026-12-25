import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Centralized status bar & system navigation bar styling utility.
/// Adheres to `.agents/rules/common-ui-components.md` and `.agents/rules/flutter-design-system-consistency.md`.
class StatusBarStyle {
  StatusBarStyle._();

  /// Returns system UI overlay style matching current brightness.
  static SystemUiOverlayStyle getSystemUiOverlayStyle({required bool isDark}) {
    if (isDark) {
      return const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      );
    } else {
      return const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
      );
    }
  }

  /// Helper to get overlay style directly from BuildContext.
  static SystemUiOverlayStyle of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return getSystemUiOverlayStyle(isDark: isDark);
  }

  /// Sets system UI overlay directly.
  static void setSystemUIOverlayStyle({required bool isDark}) {
    SystemChrome.setSystemUIOverlayStyle(
      getSystemUiOverlayStyle(isDark: isDark),
    );
  }
}
