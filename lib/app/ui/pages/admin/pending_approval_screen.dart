import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/pending_user_list_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class PendingApprovalScreen extends GetItHook<SettingController> {
  const PendingApprovalScreen({super.key});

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
                  AppStrings.T.lbl_user_approval,
                  style: TextStyle(
                    color:
                        Get.theme.customColors.black ?? const Color(0xFF202938),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Obx(
                  () => Text(
                    '${controller.pendingCount.value} requests · સભ્ય મંજૂરી',
                    style: TextStyle(
                      color: const Color(0xFF64748B),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                    ),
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
    return Obx(() {
      if (controller.isLoadingPendingUsers.value &&
          controller.pendingUsers.isEmpty) {
        return _buildShimmerLoading();
      }

      if (controller.pendingUsers.isEmpty) {
        return _buildEmptyState();
      }

      return RefreshIndicator(
        color: Get.theme.customColors.primaryColor,
        backgroundColor: Get.theme.customColors.white,
        onRefresh: () async {
          await controller.fetchPendingUsers(force: true);
        },
        child: ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: controller.pendingUsers.length,
          itemBuilder: (context, index) {
            return _buildUserCard(controller.pendingUsers[index]);
          },
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: Get.theme.customColors.primaryColor,
      backgroundColor: Get.theme.customColors.white,
      onRefresh: () async {
        await controller.fetchPendingUsers(force: true);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: CustomEmptyState(
              imagePath: AssetConstants.emptyUserApproval,
              title: AppStrings.T.lbl_no_pending_approvals,
              subtitle: AppStrings.T.lbl_all_registrations_processed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(UserModel user) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Get.theme.customColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Get.theme.customColors.primaryColor!.withValues(alpha: 0.3),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // User Info Section
          InkWell(
            onTap: () {
              if (controller.isUserBusy(user.id)) return;
              // Navigate to member details screen with member ID
              Get.toNamed(AppRoutes.memberDetailsScreen, arguments: user.id);
            },
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name Row
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24.r,
                        backgroundColor: Get.theme.customColors.primaryColor!
                            .withValues(alpha: 0.1),
                        child: Icon(
                          Icons.person_outline_rounded,
                          color: Get.theme.customColors.primaryColor,
                          size: 24.sp,
                        ),
                      ),
                      Gap(12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.formattedFullName,
                              style: TextStyle(
                                color:
                                    Get.theme.customColors.black ??
                                    const Color(0xFF202938),
                                fontWeight: FontWeight.w600,
                                fontSize: 15.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (user.locationSubtitle.isNotEmpty) ...[
                              Gap(2.h),
                              Text(
                                user.locationSubtitle,
                                style: TextStyle(
                                  color:
                                      Get.theme.customColors.greyTextColor ??
                                      const Color(0xFF64748B),
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  Gap(14.h),

                  // Details Section
                  _buildDetailRow(AssetConstants.svgMail, user.email),
                  Gap(6.h),
                  _buildDetailRow(AssetConstants.svgCall, user.mobileNumber),
                ],
              ),
            ),
          ),

          // Action Buttons (Decline / Approve)
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16.r),
                bottomRight: Radius.circular(16.r),
              ),
            ),
            padding: EdgeInsets.only(left: 12.w, right: 12.w, bottom: 12.h),
            child: Obx(
              () {
                final isDeclineRunning =
                    controller.isUserActionRunning(user.id, 'decline');
                final isApproveRunning =
                    controller.isUserActionRunning(user.id, 'approve');

                return Row(
                  children: [
                    // Decline Button
                    Expanded(
                      child: CustomElevatedButton(
                        height: 38.h,
                        text: AppStrings.T.lbl_decline,
                        isLoading: isDeclineRunning,
                        isDisabled: isDeclineRunning,
                        buttonStyle: ElevatedButton.styleFrom(
                          backgroundColor: Get.theme.customColors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        buttonTextStyle: TextStyle(
                          color: Get.theme.customColors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5.sp,
                        ),
                        onPressed: () {
                          if (controller.isUserBusy(user.id)) return;
                          _showDeclineDialog(user);
                        },
                      ),
                    ),
                    Gap(12.w),
                    // Approve Button
                    Expanded(
                      child: CustomElevatedButton(
                        height: 38.h,
                        text: AppStrings.T.lbl_approve,
                        isLoading: isApproveRunning,
                        isDisabled: isApproveRunning,
                        buttonStyle: ElevatedButton.styleFrom(
                          backgroundColor: Get.theme.customColors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        buttonTextStyle: TextStyle(
                          color: Get.theme.customColors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5.sp,
                        ),
                        onPressed: () {
                          if (controller.isUserBusy(user.id)) return;
                          controller.approveUser(user.id);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDeclineDialog(UserModel user) {
    if (controller.isUserBusy(user.id)) return;
    controller.declineNoteController.clear();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          AppStrings.T.lbl_decline_user,
          style: Get.theme.textTheme.titleMedium!.copyWith(
            color: Get.theme.customColors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.T.lbl_decline_user_msg,
              style: Get.theme.textTheme.bodyMedium!.copyWith(
                color: Get.theme.customColors.greyTextColor,
              ),
            ),
            Gap(16.h),
            TextField(
              controller: controller.declineNoteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: AppStrings.T.lbl_enter_decline_reason,
                hintStyle: Get.theme.textTheme.bodyMedium!.copyWith(
                  color: Get.theme.customColors.greyTextColor,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: Get.theme.customColors.greyBorder!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: Get.theme.customColors.primaryColor!,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              AppStrings.T.lbl_cancel,
              style: Get.theme.textTheme.labelSmall!.copyWith(
                color: Get.theme.customColors.greyTextColor,
              ),
            ),
          ),
          Obx(
            () => TextButton(
              onPressed: controller.isUserBusy(user.id)
                  ? null
                  : () {
                      final note = controller.declineNoteController.text.trim();
                      if (note.isEmpty) {
                        Get.snackbar(
                          AppStrings.T.lbl_error,
                          AppStrings.T.lbl_enter_decline_reason,
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Get.theme.customColors.red!,
                          colorText: Get.theme.customColors.white!,
                        );
                        return;
                      }
                      Get.back();
                      controller.declineUser(user.id, note);
                    },
              child: Text(
                AppStrings.T.lbl_decline,
                style: Get.theme.textTheme.labelSmall!.copyWith(
                  color: Get.theme.customColors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(dynamic icon, String text) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    Widget iconWidget;
    if (icon is IconData) {
      iconWidget = Icon(
        icon,
        size: 18.sp,
        color: Get.theme.customColors.greyTextColor,
      );
    } else if (icon is String) {
      iconWidget = CustomImageView(
        imagePath: icon,
        height: 18.sp,
        width: 18.sp,
        fit: BoxFit.contain,
      );
    } else {
      iconWidget = icon as Widget;
    }
    return Row(
      children: [
        iconWidget,
        Gap(8.w),
        Expanded(
          child: Text(
            text,
            style: Get.theme.textTheme.bodyMedium!.copyWith(
              color: Get.theme.customColors.black,
              fontSize: 13.sp,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return const ShimmerList(itemCount: 5, itemWidget: ShimmerUserCard());
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    // Fetch pending users when screen opens
    controller.fetchPendingUsers();
  }
}
