import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/controllers/business_controller.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/generated/assets.gen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';

class MyBusinessCard extends StatelessWidget {
  final String profileImage;
  final String businessName;
  final String address;
  final String phoneNumber;
  final String businessBg;
  final String? whatsappNumber;
  final String approvalStatus; // "0" = Pending, "1" = Approved, "2" = Rejected
  final String adminNote;
  final String businessId;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MyBusinessCard({
    super.key,
    this.profileImage = '',
    required this.businessName,
    required this.address,
    required this.phoneNumber,
    required this.businessBg,
    required this.approvalStatus,
    required this.adminNote,
    required this.businessId,
    this.whatsappNumber,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final String resolvedBg = businessBg.isEmpty
        ? Assets.images.png.other.pngBusinessBg.path
        : ApiEndPoint.resolveImageUrl(businessBg);

    return GestureDetector(
      onTap: _showOptionsBottomSheet,
      child: Container(
        width: MediaQuery.of(Get.context!).size.width * 0.85,
        decoration: BoxDecoration(
          color: Get.theme.customColors.white ?? Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Banner Image (tap to view big screen preview)
            GestureDetector(
              onTap: () {
                if (resolvedBg.isNotEmpty) {
                  CustomImagePreview.show(imagePath: resolvedBg);
                }
              },
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(16.r),
                  topLeft: Radius.circular(16.r),
                ),
                child: CustomImageView(
                  height: 140.h,
                  width: double.infinity,
                  imagePath: resolvedBg,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title and status badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          businessName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                                Get.theme.customColors.black ??
                                const Color(0xFF202938),
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                      Gap(8.w),
                      _buildStatusBadge(),
                    ],
                  ),
                  Gap(3.h),
                  // Address/Category
                  Text(
                    address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w400,
                      fontSize: 12.sp,
                    ),
                  ),
                  Gap(8.h),
                  // Call / WhatsApp Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _launchPhoneDialer(phoneNumber),
                          child: Container(
                            height: 36.h,
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            decoration: BoxDecoration(
                              color:
                                  (Get.theme.customColors.primaryColor ??
                                          const Color(0xFF0646A8))
                                      .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CustomImageView(
                                  height: 17.sp,
                                  width: 17.sp,
                                  imagePath: AssetConstants.svgPhoneIcon,
                                  color:
                                      Get.theme.customColors.primaryColor ??
                                      const Color(0xFF0646A8),
                                ),
                                Gap(5.w),
                                Flexible(
                                  child: Text(
                                    AppStrings.T.lbl_call,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Get.theme.customColors.primaryColor ??
                                          const Color(0xFF0646A8),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Gap(10.w),
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              _launchWhatsApp(whatsappNumber ?? phoneNumber),
                          child: Container(
                            height: 36.h,
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF28A928,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CustomImageView(
                                  height: 19.sp,
                                  width: 19.sp,
                                  imagePath: AssetConstants.svgWhatsappIcon,
                                ),
                                Gap(5.w),
                                Flexible(
                                  child: Text(
                                    "WhatsApp",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: const Color(0xFF28A928),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOptionsBottomSheet() {
    Get.bottomSheet(
      Material(
        color: Get.theme.customColors.white ?? Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4.h,
                width: 40.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Gap(12.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.T.lbl_options,
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF202938),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF64748B),
                      size: 22,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              Gap(14.h),
              // Edit Option
              Material(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12.r),
                child: InkWell(
                  onTap: () {
                    Get.back();
                    if (onEdit != null) onEdit!();
                  },
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 13.h,
                      horizontal: 16.w,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      children: [
                        CustomImageView(
                          imagePath: AssetConstants.svgEdit,
                          height: 18.w,
                          width: 18.w,
                        ),
                        Gap(14.w),
                        Text(
                          AppStrings.T.lbl_edit_business,
                          style: TextStyle(
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF202938),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Gap(10.h),

              // Delete Option
              Material(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12.r),
                child: InkWell(
                  onTap: () {
                    Get.back(); // Close bottom sheet first
                    _showDeleteConfirmation();
                  },
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 13.h,
                      horizontal: 16.w,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: const Color(0xFFFEE2E2),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      children: [
                        CustomImageView(
                          imagePath: AssetConstants.svgDeleteIcon,
                          height: 18.w,
                          width: 18.w,
                        ),
                        Gap(14.w),
                        Text(
                          AppStrings.T.lbl_delete_business,
                          style: TextStyle(
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Gap(12.h),

              // Admin Note Section (only show if rejected and note exists)
              if (approvalStatus == "2" && adminNote.isNotEmpty) ...[
                const Divider(height: 1, color: Color(0xFFF8FAFC)),
                Gap(12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: const Color(0xFFFEE2E2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: Color(0xFFDC2626),
                            size: 18,
                          ),
                          Gap(8.w),
                          Text(
                            AppStrings.T.lbl_rejection_reason,
                            style: TextStyle(
                              color: const Color(0xFFDC2626),
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Gap(6.h),
                      Text(
                        adminNote,
                        style: TextStyle(
                          fontSize: 12.sp,
                          height: 1.4,
                          color: const Color(0xFF7F1D1D),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                Gap(8.h),
              ],
            ],
          ),
        ),
      ),
      isDismissible: true,
      enableDrag: true,
    );
  }

  Widget _buildStatusBadge() {
    Color bgColor;
    Color textColor;
    String statusText;

    switch (approvalStatus) {
      case "1":
        bgColor = const Color(0xFFF0F9EB);
        textColor = const Color(0xFF28A928);
        statusText = AppStrings.T.lbl_status_approved;
        break;
      case "2":
        bgColor = const Color(0xFFFDE8E8);
        textColor = const Color(0xFFDC2626);
        statusText = AppStrings.T.lbl_status_rejected;
        break;
      case "0":
      default:
        bgColor = const Color(0xFFFFF4E8);
        textColor = const Color(0xFFF47716);
        statusText = AppStrings.T.lbl_status_pending;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: textColor,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _launchPhoneDialer(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        Get.snackbar(
          AppStrings.T.lbl_error,
          AppStrings.T.lbl_error_phone_dialer,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.T.lbl_error,
        '${AppStrings.T.lbl_error_phone_dialer_failed}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    }
  }

  void _launchWhatsApp(String phoneNumber) async {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri whatsappUri = Uri.parse('https://wa.me/$cleanNumber');
    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar(
          AppStrings.T.lbl_error,
          AppStrings.T.lbl_error_whatsapp,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.T.lbl_error,
        '${AppStrings.T.lbl_error_whatsapp_failed}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    }
  }

  void _showDeleteConfirmation() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Get.theme.customColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          AppStrings.T.lbl_delete_business,
          style: Get.theme.textTheme.titleLarge!.copyWith(
            color: Get.theme.customColors.black,
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "$businessName"? This action cannot be undone.',
          style: Get.theme.textTheme.bodyMedium!.copyWith(
            color: Get.theme.customColors.black!.withValues(alpha: 0.7),
            fontSize: 14.sp,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              AppStrings.T.lbl_cancel,
              style: TextStyle(
                color: Get.theme.customColors.black!.withValues(alpha: 0.6),
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back(); // Close dialog
              final businessController = getIt<BusinessController>();
              final homeController = getIt<HomeController>();
              await businessController.deleteBusiness(businessId);
              await homeController.userProfileApi();
              if (homeController.profileData.value.memberData != null) {
                homeController.initializeMyBusinesses(
                  homeController.profileData.value.memberData!.businessDetails,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Get.theme.customColors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              AppStrings.T.lbl_yes_delete,
              style: TextStyle(
                color: Get.theme.customColors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }
}
