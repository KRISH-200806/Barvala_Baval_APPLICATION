import 'package:get/get.dart';
import 'package:flutter/widgets.dart';
import 'package:sabhaya_parivar/generated/l10n.dart';

class AppStrings {
  AppStrings._();
  static S get T {
    final BuildContext? ctx =
        Get.context ?? Get.overlayContext ?? Get.key.currentContext;
    final S loc = ctx != null ? S.of(ctx) : S.current;
    return loc;
  }

  /// Use other temporary string here.
  /// Make sure your string is defined same as this.
  static String hello = 'Hello world';
}
