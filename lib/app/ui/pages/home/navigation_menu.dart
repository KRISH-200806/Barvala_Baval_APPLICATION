import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/home_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/sabhaya_parivar_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/setting/setting_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/business_screen.dart';
// import 'package:sabhaya_parivar/app/ui/pages/welfare/welfare_screen.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class NavigationMenu extends GetItHook<HomeController> {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        // If not on home screen (index 0), navigate to home
        if (controller.currentIndex.value != 0) {
          controller.changeIndex(0);
          return;
        }

        // If on home screen (index 0), show exit confirmation dialog
        if (kIsWeb) return;
        final shouldExit = await _showExitConfirmationDialog(context);
        if (shouldExit == true && context.mounted) {
          // Exit the app. Android: close normally through the system, so the
          // app is not killed mid-write. iOS has no app-close API, so keep
          // the previous behavior there.
          if (defaultTargetPlatform == TargetPlatform.android) {
            SystemNavigator.pop();
          } else {
            exit(0);
          }
        }
      },
      child: Obx(() {
        final bool isHome = controller.currentIndex.value == 0;
        final overlayStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isHome ? Brightness.light : Brightness.dark,
          statusBarBrightness: isHome ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _buildCurrentScreen(controller.currentIndex.value),
            ),
            bottomNavigationBar: SafeArea(
              bottom: true,
              child: Container(
                margin: EdgeInsets.only(
                  left: 18.w,
                  right: 18.w,
                  bottom:
                      (!kIsWeb &&
                          defaultTargetPlatform == TargetPlatform.android)
                      ? 10.h
                      : 0,
                ),
                decoration: BoxDecoration(
                  color: Get.theme.customColors.white,
                  borderRadius: BorderRadius.circular(30.r),
                  border: Border.all(
                    color: AppColors.defaultBorder,
                    width: 1.w,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.08),
                      blurRadius: 16.r,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      context,
                      0,
                      AssetConstants.icNavHome,
                      AppStrings.T.lbl_home,
                    ),
                    _buildNavItem(
                      context,
                      1,
                      AssetConstants.icParivar,
                      AppStrings.T.lbl_members,
                    ),
                    _buildNavItem(
                      context,
                      2,
                      AssetConstants.icNavBag,
                      AppStrings.T.lbl_businesses,
                    ),
                    _buildNavItem(
                      context,
                      3,
                      AssetConstants.icNavSetting,
                      AppStrings.T.lbl_setting,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCurrentScreen(int index) {
    // Using a key to help AnimatedSwitcher identify different screens
    switch (index) {
      case 0:
        return KeyedSubtree(key: const ValueKey(0), child: HomeScreen());
      // case 1:
      //   return const KeyedSubtree(
      //     key: ValueKey(1),
      //     child: WelfareScreen(),
      //   );
      case 1:
        return KeyedSubtree(
          key: const ValueKey(1),
          child: SabhayaParivarScreen(),
        );
      case 2:
        return KeyedSubtree(key: const ValueKey(2), child: BusinessScreen());
      default:
        return const KeyedSubtree(key: ValueKey(3), child: SettingScreen());
    }
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    String iconPath,
    String label,
  ) {
    final isSelected = controller.currentIndex.value == index;
    return GestureDetector(
      onTap: () => controller.changeIndex(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.lightBlueBg
              : Colors.transparent,
          borderRadius: BorderRadius.all(Radius.circular(24.r)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: CustomImageView(
                  height: 22.h,
                  width: 22.w,
                  imagePath: iconPath,
                  color: isSelected
                      ? AppColors.primaryBlue
                      : AppColors.secondaryText,
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: isSelected
                    ? Padding(
                        padding: EdgeInsets.only(left: 6.w),
                        child: Text(
                          label,
                          style: Get.theme.textTheme.bodySmall!.copyWith(
                            color: AppColors.primaryBlue,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _showExitConfirmationDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: Colors.white,
        elevation: 8,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: CustomImageView(
                      imagePath: AssetConstants.svgLogout,
                      height: 22.h,
                      width: 22.w,
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                  Gap(12.w),
                  Expanded(
                    child: Text(
                      AppStrings.T.lbl_exit_app,
                      style: TextStyle(
                        color: const Color(0xFF0F172A),
                        fontWeight: FontWeight.w700,
                        fontSize: 16.5.sp,
                      ),
                    ),
                  ),
                ],
              ),
              Gap(14.h),
              Text(
                AppStrings.T.lbl_exit_app_message,
                style: TextStyle(
                  color: const Color(0xFF64748B),
                  fontSize: 13.5.sp,
                  height: 1.4,
                ),
              ),
              Gap(22.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 9.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      AppStrings.T.lbl_cancel,
                      style: TextStyle(
                        color: const Color(0xFF64748B),
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Gap(10.w),
                  ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 9.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      AppStrings.T.lbl_exit,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    controller.currentIndex.value = 0;
  }
}
// import 'package:get/get.dart';
// import 'package:sabhaya_parivar/app/ui/pages/home/home_screen.dart';
// import 'package:sabhaya_parivar/app/ui/pages/setting/setting_screen.dart';
// import 'package:sabhaya_parivar/app/ui/pages/my_business/my_business_screen.dart';
// import 'package:sabhaya_parivar/app/ui/pages/welfare/welfare_screen.dart';
// import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

// class NavigationMenu extends GetItHook<HomeController> {
//   const NavigationMenu({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Obx(() {
//         switch (controller.currentIndex.value) {
//           case 0:
//             return HomeScreen();
//           case 1:
//             return const WelfareScreen();
//           case 2:
//             return MyBusinessScreen();
//           case 3:
//             return const SettingScreen();
//           default:
//             return HomeScreen();
//         }
//       }),
//       bottomNavigationBar: Obx(
//         () => Container(
//           decoration: BoxDecoration(
//             color: Get.theme.customColors.white,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withValues(alpha: 0.1),
//                 offset: const Offset(0, -3),
//                 blurRadius: 6.r,
//                 spreadRadius: 3.r,
//               ),
//             ],
//           ),
//           padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 10.w),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _buildNavItem(
//                 context,
//                 0,
//                 AssetConstants.icNavHome,
//                 AppStrings.T.lbl_home,
//               ),
//               _buildNavItem(
//                 context,
//                 1,
//                 AssetConstants.icNavHeart,
//                 AppStrings.T.lbl_welfare,
//               ),
//               _buildNavItem(
//                 context,
//                 2,
//                 AssetConstants.icNavBag,
//                 AppStrings.T.lbl_volunteers,
//               ),
//               _buildNavItem(
//                 context,
//                 3,
//                 AssetConstants.icNavSetting,
//                 AppStrings.T.lbl_setting,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildNavItem(BuildContext context, int index, String iconPath, String label) {
//     final isSelected = controller.currentIndex.value == index;
//     return GestureDetector(
//       onTap: () => controller.changeIndex(index),
//       child: Container(
//         decoration: BoxDecoration(
//           color: isSelected ? Get.theme.customColors.primaryColor : Get.theme.customColors.white,
//           borderRadius: BorderRadius.all(
//             Radius.circular(20.r),
//           ),
//         ),
//         child: Padding(
//           padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
//           child: Row(
//             children: [
//               CustomImageView(
//                 height: 20.h,
//                 imagePath: iconPath,
//                 color: isSelected ? Get.theme.customColors.white : Get.theme.customColors.darkGrey,
//               ),
//               if (isSelected)
//                 Padding(
//                   padding: EdgeInsets.only(left: 8.w),
//                   child:
//                       Text(label, style: Get.theme.textTheme.bodySmall!.copyWith(color: Get.theme.customColors.white)),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   bool get canDisposeController => false;

//   @override
//   void onDispose() {}

//   @override
//   void onInit() {
//     controller.currentIndex.value = 0;
//   }
// }
