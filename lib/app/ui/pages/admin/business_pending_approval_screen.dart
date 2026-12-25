import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/pending_business_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/generated/assets.gen.dart';

class BusinessPendingApprovalScreen extends GetItHook<SettingController> {
  const BusinessPendingApprovalScreen({super.key});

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
      child: Scaffold(backgroundColor: const Color(0xFFFFFFFF), appBar: _buildAppBar(context), body: _buildBody()),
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
                  color: Get.theme.customColors.black ?? const Color(0xFF202938),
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
                  AppStrings.T.lbl_business_approval,
                  style: TextStyle(
                    color: Get.theme.customColors.black ?? const Color(0xFF202938),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Obx(
                  () => Text(
                    '${controller.pendingBusinessCount.value} ${AppStrings.T.lbl_listings} · ${AppStrings.T.lbl_business_gujarati}',
                    style: TextStyle(color: const Color(0xFF64748B), fontSize: 12.sp, fontWeight: FontWeight.w400),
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
      if (controller.isLoadingPendingBusinesses.value && controller.pendingBusinesses.isEmpty) {
        return _buildShimmerLoading();
      }

      if (controller.pendingBusinesses.isEmpty) {
        return _buildEmptyState();
      }

      return RefreshIndicator(
        color: Get.theme.customColors.primaryColor,
        backgroundColor: Get.theme.customColors.white,
        onRefresh: () async {
          await controller.fetchPendingBusinesses(force: true);
        },
        child: ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: controller.pendingBusinesses.length,
          itemBuilder: (context, index) {
            return _buildBusinessCard(controller.pendingBusinesses[index]);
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
        await controller.fetchPendingBusinesses(force: true);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: CustomEmptyState(
              imagePath: AssetConstants.emptyBusinessApproval,
              title: AppStrings.T.lbl_no_pending_businesses,
              subtitle: AppStrings.T.lbl_all_business_processed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessCard(PendingBusinessModel business) {
    return GestureDetector(
      onTap: () {
        // Navigate to business details screen
        Get.toNamed(AppRoutes.businessDetailsScreen, arguments: business.toAdvertisement());
      },
      child: Container(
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
            // Business Banner (if available, tap to view big screen preview)
            if (business.banner.isNotEmpty)
              GestureDetector(
                onTap: () => CustomImagePreview.show(
                  imagePath: ApiEndPoint.resolveImageUrl(business.banner),
                  heroTag: 'approval_banner_${business.businessId}',
                ),
                child: Hero(
                  tag: 'approval_banner_${business.businessId}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.r),
                      topRight: Radius.circular(16.r),
                    ),
                    child: CustomImageView(
                      imagePath: ApiEndPoint.resolveImageUrl(business.banner),
                      height: 120.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

            // Business Info Section
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Business Name and Category Row
                  Row(
                    children: [
                      Container(
                        width: 48.r,
                        height: 48.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Get.theme.customColors.primaryColor!.withValues(alpha: 0.1),
                          border: Border.all(color: Get.theme.customColors.orange!, width: 1.w),
                        ),
                        child: ClipOval(
                          child: CustomImageView(
                            imagePath: (business.profile.isEmpty || business.profile == '')
                                ? Assets.images.icon.icUser.path
                                : ApiEndPoint.resolveImageUrl(business.profile),
                            fit: BoxFit.cover,
                            color: business.profile.isEmpty ? Get.theme.customColors.primaryColor : null,
                            margin: business.profile.isEmpty ? const EdgeInsets.all(8) : const EdgeInsets.all(0),
                          ),
                        ),
                      ),
                      Gap(12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              business.businessName,
                              style: TextStyle(
                                color: Get.theme.customColors.black ?? const Color(0xFF202938),
                                fontWeight: FontWeight.w600,
                                fontSize: 15.sp,
                              ),
                            ),
                            Gap(2.h),
                            Text(
                              'Owner: ${business.name} ${business.fathername}',
                              style: TextStyle(
                                color: Get.theme.customColors.greyTextColor ?? const Color(0xFF64748B),
                                fontWeight: FontWeight.w400,
                                fontSize: 12.5.sp,
                              ),
                            ),
                            Gap(2.h),
                            Text(
                              '${business.category} - ${business.subCategory}',
                              style: TextStyle(
                                color: Get.theme.customColors.greyTextColor ?? const Color(0xFF64748B),
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Gap(14.h),

                  // Details Section
                  _buildDetailRow(Icons.location_on_outlined, business.businessAddress),
                  Gap(6.h),
                  _buildDetailRow(AssetConstants.svgCall, business.phoneNumber),
                  if (business.whatsappNumber.isNotEmpty && business.whatsappNumber != business.phoneNumber) ...[
                    Gap(6.h),
                    _buildDetailRow(Icons.message_outlined, business.whatsappNumber),
                  ],
                ],
              ),
            ),

            // Action Buttons
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(16.r), bottomRight: Radius.circular(16.r)),
              ),
              padding: EdgeInsets.only(left: 12.w, right: 12.w, bottom: 12.h),
              child: Obx(
                () {
                  final isDeclineRunning =
                      controller.isBusinessActionRunning(business.businessId, 'decline');
                  final isApproveRunning =
                      controller.isBusinessActionRunning(business.businessId, 'approve');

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
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                          ),
                          buttonTextStyle: TextStyle(
                            color: Get.theme.customColors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5.sp,
                          ),
                          onPressed: () {
                            if (controller.isBusinessBusy(business.businessId)) return;
                            _showDeclineDialog(business);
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
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                          ),
                          buttonTextStyle: TextStyle(
                            color: Get.theme.customColors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5.sp,
                          ),
                          onPressed: () {
                            if (controller.isBusinessBusy(business.businessId)) return;
                            controller.approveBusiness(business.businessId);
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
      ),
    );
  }

  void _showDeclineDialog(PendingBusinessModel business) {
    if (controller.isBusinessBusy(business.businessId)) return;
    controller.declineNoteController.clear();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          AppStrings.T.lbl_decline_business,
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
              AppStrings.T.lbl_decline_business_msg,
              style: Get.theme.textTheme.bodyMedium!.copyWith(color: Get.theme.customColors.greyTextColor),
            ),
            Gap(16.h),
            TextField(
              controller: controller.declineNoteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: AppStrings.T.lbl_enter_decline_reason,
                hintStyle: Get.theme.textTheme.bodyMedium!.copyWith(color: Get.theme.customColors.greyTextColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: Get.theme.customColors.greyBorder!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: Get.theme.customColors.primaryColor!),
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
              style: Get.theme.textTheme.labelSmall!.copyWith(color: Get.theme.customColors.greyTextColor),
            ),
          ),
          Obx(
            () => TextButton(
              onPressed: controller.isBusinessBusy(business.businessId)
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
                      controller.declineBusiness(business.businessId, note);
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
    Widget iconWidget;
    if (icon is IconData) {
      iconWidget = Icon(icon, size: 18.sp, color: Get.theme.customColors.greyTextColor);
    } else if (icon is String) {
      iconWidget = CustomImageView(imagePath: icon, height: 18.sp, width: 18.sp, fit: BoxFit.contain);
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
            style: Get.theme.textTheme.bodyMedium!.copyWith(color: Get.theme.customColors.black, fontSize: 13.sp),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return const ShimmerList(itemCount: 4, itemWidget: ShimmerBusinessCard());
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    // Fetch pending businesses when screen opens
    controller.fetchPendingBusinesses();
  }
}
