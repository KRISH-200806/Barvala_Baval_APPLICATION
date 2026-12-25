import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabhaya_parivar/app/utils/helpers/extensions/extensions.dart';
import 'package:sabhaya_parivar/app/utils/helpers/injectable/injectable.dart';
import 'package:sabhaya_parivar/core/theme/status_bar_style.dart';

/// Single source of truth controller for application theming.
/// Complies with `.agents/rules/flutter-design-system-consistency.md`.
class ThemeController extends GetxController {
  static ThemeController get to => Get.find<ThemeController>();

  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedThemeMode();
  }

  /// Load persisted theme preference from SharedPreferences
  void _loadSavedThemeMode() {
    try {
      final savedTheme = getIt<SharedPreferences>().getThemeMode;
      switch (savedTheme) {
        case 'dark':
          themeMode.value = ThemeMode.dark;
          break;
        case 'system':
          themeMode.value = ThemeMode.system;
          break;
        case 'light':
        default:
          themeMode.value = ThemeMode.light;
          break;
      }
    } catch (_) {
      themeMode.value = ThemeMode.light;
    }
  }

  /// Change theme mode and persist choice to local storage
  void changeThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    try {
      final modeStr = switch (mode) {
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
      };
      getIt<SharedPreferences>().setThemeMode = modeStr;
    } catch (_) {}

    Get.changeThemeMode(mode);
    StatusBarStyle.setSystemUIOverlayStyle(isDark: isDarkMode);
  }

  /// Returns whether the current active theme is dark
  bool get isDarkMode {
    if (themeMode.value == ThemeMode.dark) return true;
    if (themeMode.value == ThemeMode.light) return false;
    return Get.isPlatformDarkMode;
  }
}
