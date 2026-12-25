import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/generated/assets.gen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';

class BusinessCard extends StatelessWidget {
  final String? businessId;
  final bool isOwner;
  final String profileImage;
  final String businessName;
  final String ownerName;
  final String address;
  final String phoneNumber;
  final String businessBg;
  final String? whatsappNumber;
  final double? width;
  final VoidCallback? onTap;
  final VoidCallback? onReportSuccess;

  const BusinessCard({
    super.key,
    this.businessId,
    this.isOwner = false,
    required this.profileImage,
    required this.businessName,
    required this.ownerName,
    required this.address,
    required this.phoneNumber,
    required this.businessBg,
    this.whatsappNumber,
    this.width,
    this.onTap,
    this.onReportSuccess,
  });

  @override
  Widget build(BuildContext context) {
    final String resolvedBg = businessBg.isEmpty
        ? Assets.images.png.other.pngBusinessBg.path
        : ApiEndPoint.resolveImageUrl(businessBg);

    final String resolvedProfile =
        (profileImage.isEmpty ||
            profileImage.contains('icUser') ||
            profileImage.contains('ic_user'))
        ? AssetConstants.svgUserApproval
        : ApiEndPoint.resolveImageUrl(profileImage);

    return InkWell(
      onTap: onTap,
      child: Container(
        width: width ?? double.infinity,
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
                  CustomImagePreview.show(
                    imagePath: resolvedBg,
                  );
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
              padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Profile + Text + optional Report menu Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                Get.theme.customColors.orange ?? const Color(0xFFF47716),
                            width: 1.2.w,
                          ),
                        ),
                        child: ClipOval(
                          child: CustomImageView(
                            imagePath: resolvedProfile,
                            fit: BoxFit.cover,
                            color: resolvedProfile.endsWith('.svg')
                                ? (Get.theme.customColors.primaryColor ??
                                      const Color(0xFF0646A8))
                                : null,
                            margin: resolvedProfile.endsWith('.svg')
                                ? EdgeInsets.all(3.w)
                                : EdgeInsets.zero,
                          ),
                        ),
                      ),
                      Gap(10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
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
                            Gap(2.h),
                            Text(
                              '$ownerName • $address',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w400,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                                  height: 15.sp,
                                  width: 15.sp,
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
                                      fontSize: 13.sp,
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

  void _launchPhoneDialer(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        Get.snackbar(
          'Error',
          'Could not launch phone dialer',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to launch phone dialer: $e',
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
          'Error',
          'Could not launch WhatsApp',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to launch WhatsApp: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    }
  }
}
