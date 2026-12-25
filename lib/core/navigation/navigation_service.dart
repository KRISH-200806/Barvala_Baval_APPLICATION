import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/routes/app_routes.dart';

/// Centralized Navigation Service abstraction wrapping GetX routing.
/// Prevents direct coupling between controllers/services and GetX navigation,
/// and guards against accidental rapid double-navigation taps.
class NavigationService extends GetxService {
  static NavigationService get to {
    if (Get.isRegistered<NavigationService>()) {
      return Get.find<NavigationService>();
    }
    return Get.put(NavigationService(), permanent: true);
  }

  DateTime _lastNavigationTime = DateTime.fromMillisecondsSinceEpoch(0);
  static const int _navigationDebounceMs = 400;

  bool _canNavigate() {
    final now = DateTime.now();
    if (now.difference(_lastNavigationTime).inMilliseconds <
        _navigationDebounceMs) {
      return false;
    }
    _lastNavigationTime = now;
    return true;
  }

  /// Navigate to a named route
  Future<T?>? toNamed<T>(
    String page, {
    dynamic arguments,
    Map<String, String>? parameters,
    bool preventDuplicates = true,
  }) {
    if (!_canNavigate()) return null;
    return Get.toNamed<T>(
      page,
      arguments: arguments,
      parameters: parameters,
      preventDuplicates: preventDuplicates,
    );
  }

  /// Replace current route with a named route
  Future<T?>? offNamed<T>(
    String page, {
    dynamic arguments,
    Map<String, String>? parameters,
    bool preventDuplicates = true,
  }) {
    if (!_canNavigate()) return null;
    return Get.offNamed<T>(
      page,
      arguments: arguments,
      parameters: parameters,
      preventDuplicates: preventDuplicates,
    );
  }

  /// Clear stack and navigate to a named route
  Future<T?>? offAllNamed<T>(
    String page, {
    dynamic arguments,
    Map<String, String>? parameters,
  }) {
    if (!_canNavigate()) return null;
    return Get.offAllNamed<T>(
      page,
      arguments: arguments,
      parameters: parameters,
    );
  }

  /// Navigate back with an optional result
  void back<T>({T? result, bool closeOverlays = false}) {
    Get.back<T>(result: result, closeOverlays: closeOverlays);
  }

  /// Helper to route to Sign In screen
  void goToSignIn() {
    offAllNamed(AppRoutes.signIn);
  }

  /// Helper to route to Main Navigation Menu (Dashboard)
  void goToNavigationMenu() {
    offAllNamed(AppRoutes.navigationMenu);
  }
}
