import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/ui/pages/my_business/my_business_screen.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class SettingScreen extends GetItHook<SettingController> {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        appBar: _buildAppBar(context),
        body: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      automaticallyImplyLeading: false,
      toolbarHeight: 70.h,
      titleSpacing: 20.w,
      title: Row(
        children: [
          if (Navigator.canPop(context)) ...[
            GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
                NavigationService.to.back();
              },
              child: Padding(
                padding: EdgeInsets.only(right: 12.w, top: 4.h, bottom: 4.h),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 25.sp,
                  color:
                      Get.theme.customColors.black ?? const Color(0xFF202938),
                ),
              ),
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.T.lbl_setting,
                  style: TextStyle(
                    color:
                        Get.theme.customColors.black ?? const Color(0xFF202938),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Text(
                  "Account & preferences",
                  style: TextStyle(
                    color: const Color(0xFF64748B),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final prefs = getIt<SharedPreferences>();
    final isAdmin = prefs.isAdmin;
    final homeController = getIt<HomeController>();

    return Obx(() {
      final memberData = homeController.profileData.value.memberData;
      final profileCompleteName =
          homeController.profileCompleteData.value.data.username;

      final String fullName = memberData != null
          ? (profileCompleteName.isNotEmpty
                ? profileCompleteName.getFormattedFullName(
                    memberData.fatherName,
                    memberData.surName,
                  )
                : memberData.name.getFormattedFullName(
                    memberData.fatherName,
                    memberData.surName,
                  ))
          : (profileCompleteName.isNotEmpty
                ? profileCompleteName
                : 'User Name');

      final village =
          (memberData?.village != null && memberData!.village.trim().isNotEmpty)
          ? memberData.village.trim()
          : 'Gujarat';
      final roleText = isAdmin ? 'Committee admin' : 'Member';
      final subTitleText = '$village · $roleText';

      final profileImage = memberData?.profileImage ?? '';
      final resolvedProfileImage = ApiEndPoint.resolveImageUrl(profileImage);
      final initials = memberData != null
          ? '${memberData.name.isNotEmpty ? memberData.name[0] : ''}${memberData.surName.isNotEmpty ? memberData.surName[0] : ''}'
                .toUpperCase()
          : 'SP';

      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        children: [
          // 1. Top Profile Card
          GestureDetector(
            onTap: () {
              Get.toNamed(AppRoutes.viewProfileScreen)?.then((_) {
                getIt<HomeController>().userProfileApi(force: true);
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 6.r,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEFF5FF),
                    ),
                    alignment: Alignment.center,
                    child: resolvedProfileImage.isNotEmpty
                        ? ClipOval(
                            child: CustomImageView(
                              imagePath: resolvedProfileImage,
                              width: 48.r,
                              height: 48.r,
                              fit: BoxFit.cover,
                              errorWidget: Center(
                                child: Text(
                                  initials.isNotEmpty ? initials : 'SP',
                                  style: TextStyle(
                                    color: const Color(0xFF0646A8),
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Text(
                            initials.isNotEmpty ? initials : 'SP',
                            style: TextStyle(
                              color: const Color(0xFF0646A8),
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  Gap(14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName.isNotEmpty ? fullName : 'User Name',
                          style: TextStyle(
                            color: const Color(0xFF202938),
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Gap(2.h),
                        Text(
                          subTitleText,
                          style: TextStyle(
                            color: const Color(0xFF64748B),
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: const Color(0xFF94A3B8),
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),

          // 2. Section "BUSINESS"
          _buildSectionHeader('BUSINESS'),
          _buildBoxCard(
            children: [
              _buildSettingItem(
                iconPath: AssetConstants.svgMyBusiness,
                iconColor: AppColors.primaryBlue,
                iconBackgroundColor: AppColors.lightBlueBg,
                title: AppStrings.T.lbl_my_businesses,
                onTap: () {
                  final homeController = getIt<HomeController>();
                  homeController.userProfileApi().then((_) {
                    if (homeController.profileData.value.memberData != null) {
                      homeController.initializeMyBusinesses(
                        homeController
                            .profileData
                            .value
                            .memberData!
                            .businessDetails,
                      );
                    }
                  });
                  Get.to(() => MyBusinessScreen());
                },
              ),
            ],
          ),

          // 3. Section "COMMITTEE" (Admin only)
          if (isAdmin) ...[
            _buildSectionHeader('COMMITTEE'),
            _buildBoxCard(
              children: [
                _buildSettingItem(
                  iconPath: AssetConstants.svgUserApproval,
                  iconColor: AppColors.primaryBlue,
                  iconBackgroundColor: AppColors.lightBlueBg,
                  title: AppStrings.T.lbl_user_approval,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildBadge(
                        controller.pendingCount,
                        backgroundColor: AppColors.primaryBlue,
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: const Color(0xFF94A3B8),
                        size: 20.sp,
                      ),
                    ],
                  ),
                  onTap: () => Get.toNamed(AppRoutes.pendingApprovalScreen),
                ),
                _buildDivider(),
                _buildSettingItem(
                  iconPath: AssetConstants.svgBusinessApproval,
                  iconColor: AppColors.sunriseOrange,
                  iconBackgroundColor: AppColors.lightOrangeBg,
                  title: AppStrings.T.lbl_business_approval,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildBadge(
                        controller.pendingBusinessCount,
                        backgroundColor: AppColors.sunriseOrange,
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: const Color(0xFF94A3B8),
                        size: 20.sp,
                      ),
                    ],
                  ),
                  onTap: () =>
                      Get.toNamed(AppRoutes.businessPendingApprovalScreen),
                ),
                _buildDivider(),
                _buildSettingItem(
                  iconPath: AssetConstants.svgAnnouncements,
                  iconColor: AppColors.sunriseOrange,
                  iconBackgroundColor: AppColors.lightOrangeBg,
                  title: AppStrings.T.lbl_announcements,
                  onTap: () => Get.toNamed(AppRoutes.announcementsScreen),
                ),
              ],
            ),
          ],

          // 4. Section "APP"
          _buildSectionHeader('APP'),
          _buildBoxCard(
            children: [
              _buildSettingItem(
                iconPath: AssetConstants.svgLanguage,
                iconColor: AppColors.agricultureGreen,
                iconBackgroundColor: AppColors.lightGreenBg,
                title: AppStrings.T.lbl_language_settings,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.selectedLanguageCode.value == 'gu'
                          ? "ગુજરાતી"
                          : "English",
                      style: TextStyle(
                        color: const Color(0xFF64748B),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Gap(4.w),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: const Color(0xFF94A3B8),
                      size: 20.sp,
                    ),
                  ],
                ),
                onTap: () => Get.toNamed(AppRoutes.selectLanguageScreen),
              ),
              _buildDivider(),
              _buildSettingItem(
                iconPath: AssetConstants.svgPrivacyPolicy,
                iconColor: AppColors.primaryBlue,
                iconBackgroundColor: AppColors.lightBlueBg,
                title: AppStrings.T.lbl_privacy_policy,
                onTap: () => Get.toNamed(AppRoutes.privacyPolicyScreen),
              ),
            ],
          ),

          // 5. Section "ACCOUNT"
          _buildSectionHeader('ACCOUNT'),
          _buildBoxCard(
            children: [
              _buildSettingItem(
                iconPath: AssetConstants.svgDelete,
                iconColor: const Color(0xFFDC2626),
                iconBackgroundColor: const Color(0xFFFEF2F2),
                iconSize: 20.h,
                title: AppStrings.T.lbl_delete_account,
                titleColor: const Color(0xFFDC2626),
                onTap: _showDeleteAccountDialog,
              ),
              _buildDivider(),
              _buildSettingItem(
                iconPath: AssetConstants.svgLogout,
                iconColor: const Color(0xFF64748B),
                iconBackgroundColor: const Color(0xFFF8FAFC),
                iconSize: 20.h,
                title: AppStrings.T.lbl_logout,
                titleColor: const Color(0xFF202938),
                onTap: _showSignoutDialog,
              ),
            ],
          ),
          Gap(24.h),
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: Text(
                'Developed by Nexeon Systems, Teqheal & Vardhanam Infotech',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF94A3B8),
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, top: 20.h, bottom: 8.h),
      child: Text(
        title,
        style: TextStyle(
          color: const Color(0xFF64748B),
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildBoxCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 1, color: Color(0xFFF8FAFC));
  }

  Widget _buildBadge(RxInt count, {Color? backgroundColor, Color? textColor}) {
    return Obx(() {
      final value = count.value;
      if (value <= 0) return const SizedBox.shrink();
      return Container(
        margin: EdgeInsets.only(right: 6.w),
        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: backgroundColor ?? const Color(0xFFF47716),
          shape: BoxShape.circle,
        ),
        child: Text(
          '$value',
          style: TextStyle(
            color: textColor ?? Colors.white,
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    });
  }

  Widget _buildSettingItem({
    String? iconPath,
    Widget? customIcon,
    Color? iconBackgroundColor,
    Color? iconColor,
    double? iconSize,
    required String title,
    Color? titleColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            if (iconPath != null || customIcon != null) ...[
              Container(
                width: 38.w,
                height: 38.h,
                decoration: BoxDecoration(
                  color: iconBackgroundColor ?? const Color(0xFFEFF5FF),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Center(
                  child:
                      customIcon ??
                      CustomImageView(
                        imagePath: iconPath,
                        height: iconSize ?? 23.h,
                        width: iconSize ?? 23.w,
                        color: iconColor ?? const Color(0xFF0646A8),
                      ),
                ),
              ),
              Gap(14.w),
            ],
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: titleColor ?? const Color(0xFF202938),
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailing != null)
              trailing
            else
              Icon(
                Icons.chevron_right_rounded,
                color: const Color(0xFF94A3B8),
                size: 20.sp,
              ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    controller.selectedReasonIndex.value = -1;
    controller.reasonController.clear();

    final reasons = [
      AppStrings.T.lbl_reason_1,
      AppStrings.T.lbl_reason_2,
      AppStrings.T.lbl_reason_3,
      AppStrings.T.lbl_reason_4,
      AppStrings.T.lbl_other,
    ];

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.85),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Icon & Title (Fixed Header)
              Container(
                width: 58.w,
                height: 58.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: const Color(0xFFFEE2E2),
                    width: 1.5.w,
                  ),
                ),
                child: Center(
                  child: CustomImageView(
                    imagePath: AssetConstants.svgDelete,
                    height: 28.h,
                    width: 28.w,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ),
              Gap(12.h),
              Text(
                AppStrings.T.lbl_delete_this_account,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18.sp,
                  color: const Color(0xFF202938),
                  letterSpacing: -0.3,
                ),
              ),
              Gap(6.h),
              Text(
                'Please select a reason why you are leaving:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF64748B),
                  height: 1.35,
                ),
              ),
              Gap(14.h),

              // 2. Scrollable Reasons List
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...List.generate(reasons.length, (index) {
                        return Obx(() {
                          final isSelected =
                              controller.selectedReasonIndex.value == index;
                          return Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: InkWell(
                              onTap: () {
                                controller.selectedReasonIndex.value = index;
                              },
                              borderRadius: BorderRadius.circular(12.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 10.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFFEF2F2)
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFFE2E8F0),
                                    width: isSelected ? 1.5.w : 1.w,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20.w,
                                      height: 20.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFFDC2626)
                                              : const Color(0xFFCBD5E1),
                                          width: 2.w,
                                        ),
                                        color: isSelected
                                            ? const Color(0xFFDC2626)
                                            : Colors.transparent,
                                      ),
                                      child: isSelected
                                          ? Center(
                                              child: Container(
                                                width: 8.w,
                                                height: 8.w,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    Gap(10.w),
                                    Expanded(
                                      child: Text(
                                        reasons[index],
                                        style: TextStyle(
                                          color: isSelected
                                              ? const Color(0xFF991B1B)
                                              : const Color(0xFF202938),
                                          fontSize: 13.sp,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        });
                      }),
                      // Text field if "Other" (index 4) is selected
                      Obx(() {
                        if (controller.selectedReasonIndex.value != 4) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(top: 4.h, bottom: 8.h),
                          child: TextFormField(
                            controller: controller.reasonController,
                            maxLines: 2,
                            textInputAction: TextInputAction.done,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: const Color(0xFF202938),
                            ),
                            decoration: InputDecoration(
                              hintText: AppStrings.T.lbl_enter_your_reason,
                              hintStyle: TextStyle(
                                color: const Color(0xFF94A3B8),
                                fontSize: 13.sp,
                              ),
                              contentPadding: EdgeInsets.all(12.w),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDC2626),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      Gap(4.h),
                      Text(
                        AppStrings.T.lbl_delete_this_account_subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF94A3B8),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Gap(16.h),

              // 3. Action Buttons (Fixed Bottom)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFF8FAFC),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          elevation: 0,
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          AppStrings.T.lbl_cancel,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Gap(12.w),
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (controller.selectedReasonIndex.value < 0) {
                            Get.snackbar(
                              AppStrings.T.lbl_error,
                              'Please select a reason for deletion',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: const Color(0xFFDC2626),
                              colorText: Colors.white,
                              duration: const Duration(seconds: 2),
                            );
                            return;
                          }

                          if (controller.selectedReasonIndex.value == 4 &&
                              controller.reasonController.text.trim().isEmpty) {
                            Get.snackbar(
                              AppStrings.T.lbl_error,
                              'Please specify your reason',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: const Color(0xFFDC2626),
                              colorText: Colors.white,
                              duration: const Duration(seconds: 2),
                            );
                            return;
                          }

                          Get.focusScope?.unfocus();
                          Get.back();
                          try {
                            final authController = getIt<AuthController>();
                            await authController.deleteAccountApi();
                          } catch (e) {
                            Get.log('❌ Error deleting account: $e');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppStrings.T.lbl_yes_delete,
                            style: TextStyle(
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierColor: Colors.black.withValues(alpha: 0.55),
      barrierDismissible: true,
    );
  }

  void _showSignoutDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58.w,
                height: 58.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                    width: 1.5.w,
                  ),
                ),
                child: Center(
                  child: CustomImageView(
                    imagePath: AssetConstants.svgLogout,
                    height: 28.h,
                    width: 28.w,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
              Gap(20.h),
              Text(
                AppStrings.T.lbl_logout_your_account_q,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 19.sp,
                  color: const Color(0xFF202938),
                  letterSpacing: -0.3,
                ),
              ),
              Gap(10.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Text(
                  AppStrings.T.lbl_logout_subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF64748B),
                    height: 1.45,
                  ),
                ),
              ),
              Gap(26.h),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46.h,
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFF8FAFC),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          elevation: 0,
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          AppStrings.T.lbl_cancel,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Gap(12.w),
                  Expanded(
                    child: SizedBox(
                      height: 46.h,
                      child: ElevatedButton(
                        onPressed: () async {
                          Get.focusScope!.unfocus();
                          Get.log('🚪 Logout button pressed');
                          Get.back();
                          Get.log(
                            '🔄 Dialog closed, calling AuthController.logoutApi()...',
                          );
                          try {
                            final authController = getIt<AuthController>();
                            Get.log('🔍 AuthController found: $authController');
                            await authController.logoutApi();
                            Get.log('✅ logoutApi() completed');
                          } catch (e) {
                            Get.log('❌ Error getting AuthController: $e');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0646A8),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppStrings.T.lbl_yes_logout,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierColor: Colors.black.withValues(alpha: 0.55),
      barrierDismissible: true,
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    final prefs = getIt<SharedPreferences>();
    if (prefs.isAdmin) {
      controller.fetchPendingUsers();
      controller.fetchPendingBusinesses();
      controller.fetchAnnouncements();
    }
    getIt<HomeController>().userProfileApi();
  }
}
